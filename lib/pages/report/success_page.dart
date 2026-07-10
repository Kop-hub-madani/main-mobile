import 'package:flutter/material.dart';

import '../../models/setoran.dart';
import '../../theme/app_theme.dart';

/// Langkah 4 — Selesai.
/// Centang hijau besar: tanda paling jelas bagi peternak bahwa
/// setorannya sudah diterima dan sedang diproses koperasi.
class SuccessPage extends StatefulWidget {
  const SuccessPage({super.key, required this.setoran});

  final Setoran setoran;

  @override
  State<SuccessPage> createState() => _SuccessPageState();
}

class _SuccessPageState extends State<SuccessPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _scale = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.setoran;

    return PopScope(
      canPop: false, // wajib lewat tombol SELESAI agar alurnya jelas
      child: Scaffold(
        backgroundColor: AppTheme.hijau,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),

                // Centang hijau besar dengan animasi muncul
                ScaleTransition(
                  scale: _scale,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      size: 100,
                      color: AppTheme.hijau,
                    ),
                  ),
                ),

                const SizedBox(height: 28),
                const Text(
                  'Setoran Terkirim!',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '${s.emoji} ${s.jumlah} ${s.satuan} ${s.barang}',
                  style: const TextStyle(fontSize: 16, color: Colors.white),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Sedang diproses koperasi ✅',
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),

                const Spacer(),

                ElevatedButton.icon(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppTheme.hijau,
                  ),
                  icon: const Icon(Icons.home, size: 30),
                  label: const Text('SELESAI'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
