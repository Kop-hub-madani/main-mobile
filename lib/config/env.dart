import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Konfigurasi environment (base URL & token API) dari file `.env`,
/// supaya bisa diganti (localhost <-> server staging) tanpa mengubah kode.
class Env {
  Env._();

  /// Dipanggil sekali di awal `main()`. Bila `.env` tidak ada (mis. belum
  /// disalin dari `.env.example`), aplikasi tetap jalan dengan nilai bawaan.
  static Future<void> load() async {
    try {
      await dotenv.load(fileName: '.env');
    } catch (_) {
      // Lanjut dengan nilai bawaan di bawah.
    }
  }

  static String get baseUrl =>
      (dotenv.maybeGet('API_BASE_URL') ?? 'http://localhost:8000').trim();

  static String get token => (dotenv.maybeGet('API_TOKEN') ?? '').trim();
}
