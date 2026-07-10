/// Hasil parsing NLP dari `POST /api/v1/setoran/voice`.
class ParsedSetoran {
  const ParsedSetoran({
    required this.komoditas,
    required this.jumlah,
    required this.satuan,
    required this.intent,
    required this.confidence,
    required this.transcript,
  });

  factory ParsedSetoran.fromJson(Map<String, dynamic> json) => ParsedSetoran(
    komoditas: json['komoditas'] as String,
    jumlah: (json['jumlah'] as num).toInt(),
    satuan: json['satuan'] as String,
    intent: json['intent'] as String? ?? 'setoran',
    confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
    transcript: json['transcript'] as String? ?? '',
  );

  final String komoditas;
  final int jumlah;
  final String satuan;
  final String intent;
  final double confidence;
  final String transcript;

  Map<String, dynamic> toJson() => {
    'komoditas': komoditas,
    'jumlah': jumlah,
    'satuan': satuan,
    'intent': intent,
    'confidence': confidence,
    'transcript': transcript,
  };
}

/// Hasil pemeriksaan foto dari `POST /api/v1/setoran/verify`.
class VerificationResult {
  const VerificationResult({
    required this.visualCount,
    required this.status,
    required this.confidence,
    required this.notes,
  });

  factory VerificationResult.fromJson(Map<String, dynamic> json) =>
      VerificationResult(
        visualCount: (json['visual_count'] as num?)?.toInt() ?? 0,
        status: json['status'] as String? ?? 'unknown',
        confidence: (json['confidence'] as num?)?.toDouble() ?? 0,
        notes: json['notes'] as String? ?? '',
      );

  final int visualCount;
  final String status;
  final double confidence;
  final String notes;

  Map<String, dynamic> toJson() => {
    'visual_count': visualCount,
    'status': status,
    'confidence': confidence,
    'notes': notes,
  };
}
