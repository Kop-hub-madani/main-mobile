import 'dart:convert';

import 'package:flutter/material.dart';

import '../../models/setoran.dart';
import '../../theme/app_theme.dart';
import 'camera_page.dart';

/// Langkah 2 — Konfirmasi hasil NLP.
/// Menampilkan hasil ucapan secara visual (emoji + angka besar) sehingga
/// peternak dengan literasi rendah cukup melihat gambarnya:
/// benar -> LANJUT, salah -> ULANGI bicara.
class ConfirmPage extends StatelessWidget {
  const ConfirmPage({super.key, required this.setoran});

  final Setoran setoran;

  Future<void> _lanjut(BuildContext context) async {
    final hasil = await Navigator.of(context).push<Setoran>(
      MaterialPageRoute(builder: (_) => CameraPage(setoran: setoran)),
    );
    if (hasil != null && context.mounted) {
      Navigator.of(context).pop(hasil);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Periksa Setoran')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              const Text(
                'Apakah sudah benar?',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const Spacer(),

              // Kartu hasil — sangat visual: emoji besar + angka besar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 36),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppTheme.hijau, width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x22000000), blurRadius: 16),
                  ],
                ),
                child: Column(
                  children: [
                    Text(setoran.emoji, style: const TextStyle(fontSize: 90)),
                    const SizedBox(height: 12),
                    Text(
                      '${setoran.jumlah}',
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.hijau,
                        height: 1,
                      ),
                    ),
                    Text(
                      '${setoran.satuan} ${setoran.barang}'.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Hasil NLP -> JSON (transparansi data yang dikirim)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: const Text(
                  '🧾 Data (JSON)',
                  style: TextStyle(fontSize: 15, color: AppTheme.abu),
                ),
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF263238),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      const JsonEncoder.withIndent(
                        '  ',
                      ).convert(setoran.toJson()),
                      style: const TextStyle(
                        color: Color(0xFFA5D6A7),
                        fontSize: 13,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Dua tombol besar: benar / ulangi
              ElevatedButton.icon(
                onPressed: () => _lanjut(context),
                icon: const Icon(Icons.check_circle, size: 32),
                label: const Text('BENAR, LANJUT'),
              ),
              const SizedBox(height: 14),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.kuning,
                  side: const BorderSide(color: AppTheme.kuning, width: 2),
                ),
                icon: const Icon(Icons.replay, size: 32),
                label: const Text('ULANGI BICARA'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
