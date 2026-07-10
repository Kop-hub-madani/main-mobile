import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../models/setoran.dart';
import '../../services/nlp_parser.dart';
import '../../services/setoran_service.dart';
import '../../theme/app_theme.dart';
import 'confirm_page.dart';

/// Langkah 1 — Input suara.
/// Peternak menekan tombol mikrofon lalu mengucapkan, misalnya:
/// "Setoran 200 telur". Hasil ucapan diubah menjadi JSON oleh [NlpParser].
class VoiceInputPage extends StatefulWidget {
  const VoiceInputPage({super.key});

  @override
  State<VoiceInputPage> createState() => _VoiceInputPageState();
}

class _VoiceInputPageState extends State<VoiceInputPage>
    with SingleTickerProviderStateMixin {
  final SpeechToText _speech = SpeechToText();

  bool _speechTersedia = false;
  bool _mendengarkan = false;
  bool _sedangDiproses = false;
  double _levelSuara = 0;
  String _teksUcapan = '';
  String? _pesanGagal;
  Timer? _volumeTimer;

  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.9,
      upperBound: 1.1,
    )..repeat(reverse: true);
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    try {
      _speechTersedia = await _speech.initialize(
        onStatus: (status) {
          if (status == 'notListening' || status == 'done') {
            _volumeTimer?.cancel();
            if (mounted) {
              setState(() {
                _mendengarkan = false;
                _levelSuara = 0.0;
              });
            }
            // Mesin speech-to-text kadang berhenti sendiri (mis. jeda
            // terlalu lama) tanpa pernah mengirim finalResult.
            // Biarkan pengguna mengecek teks terlebih dahulu.
          }
        },
        onError: (_) {
          if (mounted) setState(() => _mendengarkan = false);
        },
      );
    } catch (_) {
      _speechTersedia = false;
    }
    if (mounted) setState(() {});
  }

  Future<void> _mulaiDengar() async {
    if (!_speechTersedia) return;
    setState(() {
      _teksUcapan = '';
      _pesanGagal = null;
      _mendengarkan = true;
      _sedangDiproses = false;
      _levelSuara = 0;
    });
    _volumeTimer?.cancel();
    _volumeTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (!mounted || !_mendengarkan) {
        timer.cancel();
        return;
      }
      setState(() {
        _levelSuara = 0.15 + (Random().nextDouble() * 0.6);
      });
    });

    await _speech.listen(
      onResult: _hasilUcapan,
      onSoundLevelChange: _padaLevelSuara,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        localeId: 'id_ID',
      ),
    );
  }

  /// Dipanggil dari tombol utama saat sedang mendengarkan — berhenti lalu
  /// langsung proses apa pun yang sempat terdengar, tanpa menunggu status
  /// akhir mesin (yang tidak selalu dikirim).
  Future<void> _berhentiDengar() async {
    _volumeTimer?.cancel();
    await _speech.stop();
    if (mounted) {
      setState(() {
        _mendengarkan = false;
        _levelSuara = 0.0;
      });
    }
  }

  void _padaLevelSuara(double level) {
    if (!mounted) return;
    // Rentang desibel dari paket ini tidak konsisten antar perangkat,
    // jadi dipetakan ke 0..1 sebagai indikator relatif saja (bukan literal).
    setState(() => _levelSuara = ((level + 2) / 12).clamp(0.0, 1.0));
  }

  void _hasilUcapan(SpeechRecognitionResult hasil) {
    setState(() => _teksUcapan = hasil.recognizedWords);
  }

  void _prosesJikaAda() {
    if (_sedangDiproses || _teksUcapan.trim().isEmpty) return;
    _prosesTeks(_teksUcapan);
  }

  /// Alternatif suara: ketik langsung teks setoran, mis. "Setoran 200 telur".
  Future<void> _bukaInputManual() async {
    final ctrl = TextEditingController();
    final teks = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ketik Setoran'),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          textInputAction: TextInputAction.done,
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
          decoration: const InputDecoration(
            hintText: 'Contoh: Setoran 200 telur',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(ctrl.text),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (!mounted || teks == null || teks.trim().isEmpty) return;

    // Dialog masih dalam proses transisi keluar tepat setelah pop — push
    // rute baru di frame yang sama memicu assertion Flutter Web
    // "_dependents.isEmpty is not true". Beri jeda selebar durasi transisi
    // dialog dulu sebelum pindah layar.
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    await _prosesTeks(teks);
  }

  /// Ubah teks menjadi data setoran lewat API NLP (`/setoran/voice`), lalu
  /// ke layar konfirmasi. Bila server tak terjangkau (mis. sinyal lemah),
  /// jatuh ke parser lokal offline agar peternak tetap bisa lanjut.
  Future<void> _prosesTeks(String teks) async {
    if (_sedangDiproses) return;
    setState(() {
      _sedangDiproses = true;
      _pesanGagal = null;
    });

    Setoran? setoran;
    try {
      final parsed = await SetoranService.instance.voice(text: teks);
      setoran = Setoran.fromParsed(parsed);
    } catch (_) {
      setoran = NlpParser.parse(teks);
    }

    final hasilSetoran = setoran;
    if (hasilSetoran == null) {
      setState(() {
        _pesanGagal =
            'Maaf, belum dipahami.\nCoba ucapkan seperti: "Setoran 200 telur"';
        _sedangDiproses = false;
      });
      return;
    }

    if (!mounted) return;
    final hasil = await Navigator.of(context).push<Setoran>(
      MaterialPageRoute(builder: (_) => ConfirmPage(setoran: hasilSetoran)),
    );
    if (!mounted) return;
    if (hasil != null) {
      // Selesai — kembalikan data setoran ke Beranda.
      Navigator.of(context).pop(hasil);
    } else {
      // Pengguna memilih ULANGI — kembali siap mendengar.
      setState(() {
        _teksUcapan = '';
        _pesanGagal = null;
        _sedangDiproses = false;
      });
    }
  }

  @override
  void dispose() {
    _volumeTimer?.cancel();
    _pulse.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.krem,
      body: SafeArea(
        child: Column(
          children: [
            // Curved Header styled identical to Home page header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 16, 24, 24),
              decoration: const BoxDecoration(
                color: AppTheme.hijau, // Red under the new theme
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'Lapor Setoran',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Suara ke Teks Otomatis',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Scrollable Content (Middle Area)
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    // Ikon status — bulat lembut
                    ScaleTransition(
                      scale: _mendengarkan ? _pulse : const AlwaysStoppedAnimation(1),
                      child: Container(
                        width: 130,
                        height: 130,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppTheme.hijauMuda,
                        ),
                        child: Icon(
                          _mendengarkan ? Icons.stop_rounded : Icons.mic_rounded,
                          size: 56,
                          color: AppTheme.hijau,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),

                    Text(
                      _mendengarkan
                          ? 'Sedang Mendengarkan...'
                          : (_teksUcapan.isNotEmpty
                              ? 'Periksa Teks Anda'
                              : 'Tekan Mikrofon untuk Mulai'),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Ucapkan setoran Anda dengan jelas dan suara lantang.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: AppTheme.abu),
                    ),
                    const SizedBox(height: 24),

                    // Meteran volume
                    Row(
                      children: [
                        const Text(
                          'Volume Suara',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        Text(
                          '${(_levelSuara * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.hijau,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: LinearProgressIndicator(
                        value: _mendengarkan ? _levelSuara : 0,
                        minHeight: 10,
                        backgroundColor: const Color(0xFFE0E0E0),
                        valueColor: const AlwaysStoppedAnimation(AppTheme.hijau),
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Kotak tips
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: const BoxDecoration(
                        color: AppTheme.hijauMuda,
                        borderRadius: BorderRadius.all(Radius.circular(14)),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.lightbulb_outline,
                            size: 20,
                            color: AppTheme.kuning,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Ucapkan dengan jelas, contoh: "Setoran 200 telur"',
                              style: TextStyle(fontSize: 13, color: AppTheme.abu),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_teksUcapan.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: const Color(0xFFEEEEEE)),
                        ),
                        child: Text(
                          '"$_teksUcapan"',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],

                    if (_pesanGagal != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _pesanGagal!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 13, color: AppTheme.merah),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            // Static Action Buttons (Docked at the Bottom)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Logika tombol dinamis (Cek / Review phase)
                  if (_sedangDiproses) ...[
                    const SizedBox(
                      height: 52,
                      child: Center(
                        child: SizedBox(
                          width: 26,
                          height: 26,
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            color: AppTheme.hijau,
                          ),
                        ),
                      ),
                    ),
                  ] else if (_mendengarkan) ...[
                    ElevatedButton.icon(
                      onPressed: _berhentiDengar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.merah,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.stop_rounded, size: 22),
                      label: const Text('Selesai Bicara'),
                    ),
                  ] else if (_teksUcapan.isNotEmpty) ...[
                    ElevatedButton.icon(
                      onPressed: _prosesJikaAda,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.hijau,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.check_circle_outline_rounded, size: 22),
                      label: const Text('Benar, Lanjut'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _mulaiDengar,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.kuning,
                        side: const BorderSide(color: AppTheme.kuning, width: 1.5),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.replay_rounded, size: 20),
                      label: const Text('Ulangi Bicara'),
                    ),
                    const SizedBox(height: 12),
                    TextButton.icon(
                      onPressed: _bukaInputManual,
                      icon: const Icon(Icons.keyboard_alt_outlined, size: 18),
                      label: const Text('Ketik Manual'),
                    ),
                  ] else ...[
                    ElevatedButton.icon(
                      onPressed: _speechTersedia ? _mulaiDengar : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.hijau,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.mic_rounded, size: 22),
                      label: const Text('Mulai Bicara'),
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      onPressed: _bukaInputManual,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.kuning,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      icon: const Icon(Icons.keyboard_alt_outlined, size: 22),
                      label: const Text('Ketik Manual'),
                    ),
                  ],

                  // Bantuan bila mikrofon tidak tersedia (mis. emulator/demo):
                  // tombol contoh agar alur tetap bisa dicoba.
                  if (!_speechTersedia) ...[
                    const SizedBox(height: 16),
                    const Text(
                      'Mikrofon tidak tersedia di perangkat ini. Coba dengan contoh:',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppTheme.abu),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: [
                        for (final contoh in const [
                          'Setoran 200 telur',
                          'Setoran 5 ekor ayam',
                          'Setoran 10 liter susu',
                        ])
                          ActionChip(
                            backgroundColor: AppTheme.hijauMuda,
                            label: Text(
                              contoh,
                              style: const TextStyle(fontSize: 13),
                            ),
                            onPressed: () => _prosesTeks(contoh),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
