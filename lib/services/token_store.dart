import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Penyimpanan token JWT (access_token) secara aman di perangkat, agar
/// sesi login bertahan setelah aplikasi ditutup.
class TokenStore {
  TokenStore._();

  static final TokenStore instance = TokenStore._();

  static const _storage = FlutterSecureStorage();
  static const _key = 'access_token';

  /// Cache di memori supaya [ApiClient] bisa membaca token secara sinkron.
  String? current;

  Future<void> save(String token) async {
    current = token;
    await _storage.write(key: _key, value: token);
  }

  Future<void> clear() async {
    current = null;
    await _storage.delete(key: _key);
  }

  /// Dipanggil sekali saat aplikasi dibuka untuk memuat token tersimpan.
  Future<String?> restore() async {
    current = await _storage.read(key: _key);
    return current;
  }
}
