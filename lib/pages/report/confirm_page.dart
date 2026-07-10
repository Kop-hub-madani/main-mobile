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
              const SizedBox(height: 8),
              const Text(
                'Apakah sudah benar?',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              const Spacer(),

              // Kartu hasil — sangat visual: emoji besar + angka besar
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 28),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.hijau, width: 2),
                  boxShadow: const [
                    BoxShadow(color: Color(0x1A000000), blurRadius: 14),
                  ],
                ),
                child: Column(
                  children: [
                    Text(setoran.emoji, style: const TextStyle(fontSize: 72)),
                    const SizedBox(height: 10),
                    Text(
                      '${setoran.jumlah}',
                      style: const TextStyle(
                        fontSize: 52,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.hijau,
                        height: 1,
                      ),
                    ),
                    Text(
                      '${setoran.satuan} ${setoran.barang}'.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Hasil NLP -> JSON (transparansi data yang dikirim)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(
                      Icons.receipt_long_outlined,
                      size: 16,
                      color: AppTheme.abu,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Data (JSON)',
                      style: TextStyle(fontSize: 12, color: AppTheme.abu),
                    ),
                  ],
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
                        fontSize: 12,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Dua tombol: benar / ulangi
              ElevatedButton.icon(
                onPressed: () => _lanjut(context),
                icon: const Icon(Icons.check_circle, size: 22),
                label: const Text('BENAR, LANJUT'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.kuning,
                  side: const BorderSide(color: AppTheme.kuning, width: 1.5),
                ),
                icon: const Icon(Icons.replay, size: 20),
                label: const Text('ULANGI BICARA'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
