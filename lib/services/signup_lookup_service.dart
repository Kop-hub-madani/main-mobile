
import '../models/koperasi.dart';
import '../models/wilayah.dart';
import 'api_client.dart';

/// Endpoint publik (tanpa token) khusus untuk mengisi form Masuk/Daftar:
/// daftar koperasi yang sudah disetujui, dan wilayah per koperasi.
class SignupLookupService {
  SignupLookupService._();

  static final SignupLookupService instance = SignupLookupService._();

  Future<List<Koperasi>> listKoperasi({String? q}) async {
    final json = await ApiClient.instance.getJson(
      '/api/v1/auth/koperasi',
      query: {
        'limit': '50',
        'offset': '0',
        if (q != null && q.trim().isNotEmpty) 'q': q.trim(),
      },
    );
    final items = json['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => Koperasi.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Wilayah>> listWilayah(String koperasiRef) async {
    final json = await ApiClient.instance.getJson(
      '/api/v1/auth/koperasi/$koperasiRef/wilayah',
      query: {'limit': '50', 'offset': '0'},
    );
    final items = json['items'] as List<dynamic>? ?? [];
    return items
        .map((e) => Wilayah.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
