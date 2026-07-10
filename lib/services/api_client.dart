import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';
import 'token_store.dart';

/// Dilempar saat backend membalas dengan status non-2xx atau respons
/// tidak bisa diproses. [message] sudah diekstrak dari field `detail`
/// backend (string tunggal atau daftar error validasi Pydantic).
class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Klien HTTP tipis untuk backend Kop-Hub Madani.
///
/// Menyertakan header `Authorization: Bearer <token>` dari sesi login
/// yang sedang aktif ([TokenStore]), jatuh ke [Env.token] (`.env`) bila
/// belum ada sesi — memudahkan uji endpoint tanpa login saat pengembangan.
class ApiClient {
  ApiClient._();

  static final ApiClient instance = ApiClient._();

  Map<String, String> get _authHeaders {
    final token = TokenStore.instance.current ?? Env.token;
    return token.isEmpty ? {} : {'Authorization': 'Bearer $token'};
  }









  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('${Env.baseUrl}$path');
    return query == null || query.isEmpty
        ? uri
        : uri.replace(queryParameters: query);
  }

  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? query,
  }) async {
    final response = await http.get(_uri(path, query), headers: _authHeaders);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postMultipart(
    String path, {
    Map<String, String> fields = const {},
    String? fileField,
    List<int>? fileBytes,
    String? fileName,
  }) async {
    final request = http.MultipartRequest('POST', _uri(path))
      ..headers.addAll(_authHeaders)
      ..fields.addAll(fields);

    if (fileField != null && fileBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          fileField,
          fileBytes,
          filename: fileName ?? 'foto.jpg',
        ),
      );
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _decode(response);
  }

  Future<Map<String, dynamic>> postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      _uri(path),
      headers: {'Content-Type': 'application/json', ..._authHeaders},
      body: jsonEncode(body),
    );
    return _decode(response);
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(
        _pesanKesalahan(response),
        statusCode: response.statusCode,
      );
    }
    if (response.body.isEmpty) return {};
    final decoded = jsonDecode(response.body);
    return decoded is Map<String, dynamic> ? decoded : {'data': decoded};
  }

  /// Backend membalas error sebagai `{"detail": "pesan"}` atau
  /// `{"detail": [{"msg": "...", ...}, ...]}` (validasi Pydantic).
  String _pesanKesalahan(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final detail = decoded['detail'];
        if (detail is String) return detail;
        if (detail is List) {
          return detail
              .map((e) => e is Map ? (e['msg'] ?? e.toString()) : e.toString())
              .join('\n');
        }
      }
    } catch (_) {
      // Respons bukan JSON valid — pakai pesan umum di bawah.
    }
    return 'Permintaan gagal (${response.statusCode})';
  }
}
