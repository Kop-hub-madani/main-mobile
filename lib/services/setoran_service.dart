import '../models/setoran_api.dart';
import 'api_client.dart';

/// Integrasi tiga endpoint Setoran (NLP suara, verifikasi ComVis, submit).
class SetoranService {
  SetoranService._();

  static final SetoranService instance = SetoranService._();

  /// `POST /api/v1/setoran/voice` — kirim teks ucapan (hasil speech-to-text
  /// lokal atau ketik manual), backend mengembalikan data terstruktur.
  Future<ParsedSetoran> voice({required String text}) async {
    final json = await ApiClient.instance.postMultipart(
      '/api/v1/setoran/voice',
      fields: {'text': text},
    );
    return ParsedSetoran.fromJson(json);
  }

  /// `POST /api/v1/setoran/verify` — kirim foto bukti + klaim jumlah,
  /// backend membalas hasil hitung visual (computer vision).
  Future<VerificationResult> verify({
    required List<int> imageBytes,
    required String imageName,
    required String komoditas,
    required int jumlahKlaim,
    required String satuan,
  }) async {
    final json = await ApiClient.instance.postMultipart(
      '/api/v1/setoran/verify',
      fields: {
        'komoditas': komoditas,
        'jumlah_klaim': '$jumlahKlaim',
        'satuan': satuan,
      },
      fileField: 'image',
      fileBytes: imageBytes,
      fileName: imageName,
    );
    return VerificationResult.fromJson(json);
  }

  /// `POST /api/v1/setoran/submit` — kirim gabungan hasil NLP + verifikasi
  /// untuk disimpan koperasi.
  Future<void> submit({
    required ParsedSetoran parsed,
    required VerificationResult verification,
  }) {
    return ApiClient.instance.postJson('/api/v1/setoran/submit', {
      'parsed': parsed.toJson(),
      'verification': verification.toJson(),
    });
  }
}
