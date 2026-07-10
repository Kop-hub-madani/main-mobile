import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/setoran.dart';
import '../../models/setoran_api.dart';
import '../../services/setoran_service.dart';
import '../../theme/app_theme.dart';
import 'success_page.dart';

/// Langkah 3 — Foto bukti.
/// Layar menampilkan instruksi visual: foto tumpukan barang setoran,
/// lalu tombol besar "KIRIM KE KOPERASI".
class CameraPage extends StatefulWidget {
  const CameraPage({super.key, required this.setoran});

  final Setoran setoran;

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  final ImagePicker _picker = ImagePicker();

  XFile? _foto;
  bool _mengirim = false;

  Future<void> _ambilFoto() async {
    try {
      final foto = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 70, // hemat data untuk daerah minim sinyal
        maxWidth: 1280,
      );
      if (foto != null && mounted) {
        setState(() => _foto = foto);
      }
    } catch (_) {
      // Kamera tidak tersedia (mis. emulator) — tawarkan galeri.
      if (!mounted) return;
      final foto = await _picker.pickImage(source: ImageSource.gallery);
      if (foto != null && mounted) {
        setState(() => _foto = foto);
      }
    }
  }

  Future<void> _kirim() async {
    final foto = _foto;
    if (foto == null) return;

    setState(() => _mengirim = true);
    widget.setoran.fotoPath = foto.path;

    // Data yang sama seperti yang dikirim/diterima dari `/setoran/voice`.
    // Bila setoran ini diproses secara offline (tanpa API), susun sendiri
    // dari data lokal supaya submit tetap punya bentuk "parsed" yang benar.
    final parsed =
        widget.setoran.parsed ??
        ParsedSetoran(
          komoditas: widget.setoran.barang,
          jumlah: widget.setoran.jumlah,
          satuan: widget.setoran.satuan,
          intent: 'setoran',
          confidence: 1.0,
          transcript:
              '${widget.setoran.jumlah} ${widget.setoran.satuan} ${widget.setoran.barang}',
        );

    try {
      final bytes = await foto.readAsBytes();
      final verification = await SetoranService.instance.verify(
        imageBytes: bytes,
        imageName: foto.name,
        komoditas: parsed.komoditas,
        jumlahKlaim: parsed.jumlah,
        satuan: parsed.satuan,
      );
      await SetoranService.instance.submit(
        parsed: parsed,
        verification: verification,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _mengirim = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengirim ke koperasi: $e')),
      );
      return;
    }

    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SuccessPage(setoran: widget.setoran)),
    );
    if (!mounted) return;
    // Selesai — kembalikan setoran ke halaman sebelumnya (menuju Beranda).
    Navigator.of(context).pop(widget.setoran);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.setoran;

    return Scaffold(
      backgroundColor: AppTheme.krem,
      body: SafeArea(
        child: Column(
          children: [
            // Curved Header styled identical to Home page header but in red
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(12, 16, 24, 24),
              decoration: const BoxDecoration(
                color: AppTheme.hijau, // Red under new theme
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
                          'Foto Bukti',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          'Ambil foto bukti setoran Anda',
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

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.photo_camera_outlined,
                          size: 20,
                          color: Colors.black87,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Foto tumpukan ${s.barang} Anda',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Supaya koperasi bisa memeriksa ${s.jumlah} ${s.satuan} ${s.barang}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 13, color: AppTheme.abu),
                    ),
                    const SizedBox(height: 18),

                    // Area foto: instruksi visual atau hasil foto
                    Expanded(
                      child: GestureDetector(
                        onTap: _mengirim ? null : _ambilFoto,
                        child: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: AppTheme.hijauMuda,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                              color: AppTheme.hijau,
                              width: 2,
                              strokeAlign: BorderSide.strokeAlignInside,
                            ),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: _foto != null
                              ? (kIsWeb
                                    ? Image.network(_foto!.path, fit: BoxFit.cover)
                                    : Image.file(
                                        File(_foto!.path),
                                        fit: BoxFit.cover,
                                      ))
                              : Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      s.emoji,
                                      style: const TextStyle(fontSize: 60),
                                    ),
                                    const SizedBox(height: 12),
                                    const Icon(
                                      Icons.photo_camera,
                                      size: 52,
                                      color: AppTheme.hijau,
                                    ),
                                    const SizedBox(height: 10),
                                    const Text(
                                      'Tekan di sini\nuntuk membuka kamera',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppTheme.hijau,
                                        fontWeight: FontWeight.w600,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    if (_foto != null && !_mengirim)
                      TextButton.icon(
                        onPressed: _ambilFoto,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Foto Ulang'),
                      ),

                    // Tombol kirim — aktif setelah ada foto
                    ElevatedButton.icon(
                      onPressed: (_foto != null && !_mengirim) ? _kirim : null,
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                      ),
                      icon: _mengirim
                          ? const SizedBox(
                              width: 26,
                              height: 26,
                              child: CircularProgressIndicator(
                                strokeWidth: 3,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send, size: 30),
                      label: Text(_mengirim ? 'MENGIRIM...' : 'KIRIM KE KOPERASI'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
