import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../models/setoran.dart';
import '../../services/nlp_parser.dart';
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
  String _teksUcapan = '';
  String? _pesanGagal;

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
            if (mounted) setState(() => _mendengarkan = false);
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
    });
    await _speech.listen(
      onResult: _hasilUcapan,
      listenOptions: SpeechListenOptions(
        partialResults: true,
        localeId: 'id_ID',
      ),
    );
  }

  Future<void> _berhentiDengar() async {
    await _speech.stop();
    if (mounted) setState(() => _mendengarkan = false);
  }

  void _hasilUcapan(SpeechRecognitionResult hasil) {
    setState(() => _teksUcapan = hasil.recognizedWords);
    if (hasil.finalResult && _teksUcapan.isNotEmpty) {
      _prosesTeks(_teksUcapan);
    }
  }

  /// Ubah teks menjadi data setoran (NLP -> JSON), lalu ke layar konfirmasi.
  Future<void> _prosesTeks(String teks) async {
    final setoran = NlpParser.parse(teks);
    if (setoran == null) {
      setState(() {
        _pesanGagal =
            'Maaf, belum dipahami.\nCoba ucapkan seperti: "Setoran 200 telur"';
      });
      return;
    }

    final hasil = await Navigator.of(context).push<Setoran>(
      MaterialPageRoute(builder: (_) => ConfirmPage(setoran: setoran)),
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
      });
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _speech.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lapor Setoran')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Text(
                _mendengarkan
                    ? 'Silakan bicara...'
                    : 'Tekan mikrofon, lalu ucapkan setoran Anda',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Contoh: "Setoran 200 telur"',
                style: TextStyle(fontSize: 17, color: AppTheme.abu),
              ),
              const Spacer(),

              // Tombol mikrofon besar dengan animasi denyut saat mendengarkan
              GestureDetector(
                onTap: _mendengarkan ? _berhentiDengar : _mulaiDengar,
                child: ScaleTransition(
                  scale: _mendengarkan
                      ? _pulse
                      : const AlwaysStoppedAnimation(1),
                  child: Container(
                    width: 190,
                    height: 190,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _mendengarkan ? AppTheme.merah : AppTheme.hijau,
                      boxShadow: [
                        BoxShadow(
                          color:
                              (_mendengarkan ? AppTheme.merah : AppTheme.hijau)
                                  .withValues(alpha: 0.4),
                          blurRadius: 30,
                          spreadRadius: _mendengarkan ? 10 : 2,
                        ),
                      ],
                    ),
                    child: Icon(
                      _mendengarkan ? Icons.hearing : Icons.mic,
                      size: 90,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),

              // Teks yang terdengar
              if (_teksUcapan.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.hijauMuda,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    '"$_teksUcapan"',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),

              if (_pesanGagal != null) ...[
                const SizedBox(height: 12),
                Text(
                  _pesanGagal!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 17, color: AppTheme.merah),
                ),
              ],

              const Spacer(),

              // Bantuan bila mikrofon tidak tersedia (mis. emulator/demo):
              // tombol contoh agar alur tetap bisa dicoba.
              if (!_speechTersedia) ...[
                const Text(
                  'Mikrofon tidak tersedia di perangkat ini.\nCoba dengan contoh:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 15, color: AppTheme.abu),
                ),
                const SizedBox(height: 10),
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
                          style: const TextStyle(fontSize: 16),
                        ),
                        onPressed: () => _prosesTeks(contoh),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
