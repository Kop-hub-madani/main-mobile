import 'package:flutter/material.dart';

import '../models/setoran.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'login_page.dart';
import 'report/voice_input_page.dart';

/// Beranda — dibuat sesederhana mungkin untuk anggota koperasi desa:
/// satu tombol besar "LAPOR SETORAN", sisanya hanya riwayat visual.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Setoran> _riwayat = [];

  String get _salam {
    final jam = DateTime.now().hour;
    if (jam < 11) return 'Selamat Pagi';
    if (jam < 15) return 'Selamat Siang';
    if (jam < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  Future<void> _laporSetoran() async {
    final hasil = await Navigator.of(
      context,
    ).push<Setoran>(MaterialPageRoute(builder: (_) => const VoiceInputPage()));
    if (hasil != null && mounted) {
      setState(() => _riwayat.insert(0, hasil));
    }
  }

  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari aplikasi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (yakin != true || !mounted) return;

    await AuthService.instance.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Kepala halaman: salam + nama + tombol keluar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(22, 18, 10, 24),
              decoration: const BoxDecoration(
                color: AppTheme.hijau,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: Colors.white,
                    backgroundImage: user?.fotoUrl != null
                        ? NetworkImage(user!.fotoUrl!)
                        : null,
                    child: user?.fotoUrl == null
                        ? const Text('👨‍🌾', style: TextStyle(fontSize: 22))
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _salam,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.white70,
                          ),
                        ),
                        Text(
                          user?.nama ?? 'Anggota Koperasi',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: _keluar,
                    icon: const Icon(
                      Icons.logout,
                      color: Colors.white,
                      size: 24,
                    ),
                    tooltip: 'Keluar',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Tombol utama: LAPOR SETORAN (aksi satu-satunya yang penting)
            GestureDetector(
              onTap: _laporSetoran,
              child: Container(
                width: 188,
                height: 188,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF43A047), AppTheme.hijau],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: AppTheme.hijau.withValues(alpha: 0.35),
                      blurRadius: 22,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.mic_rounded, size: 68, color: Colors.white),
                    SizedBox(height: 6),
                    Text(
                      'LAPOR\nSETORAN',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Tekan tombol, lalu ucapkan setoran Anda',
              style: TextStyle(fontSize: 13, color: AppTheme.abu),
            ),

            const SizedBox(height: 22),

            // Riwayat setoran — visual, tanpa banyak teks
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(22, 18, 22, 0),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: [
                    BoxShadow(color: Color(0x14000000), blurRadius: 12),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: const [
                        Icon(
                          Icons.assignment_outlined,
                          size: 18,
                          color: Colors.black87,
                        ),
                        SizedBox(width: 6),
                        Text(
                          'Riwayat Setoran',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: _riwayat.isEmpty
                          ? const Center(
                              child: Text(
                                'Belum ada setoran.\nTekan tombol hijau di atas! 👆',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.abu,
                                  height: 1.5,
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.only(bottom: 24),
                              itemCount: _riwayat.length,
                              separatorBuilder: (_, unused) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) =>
                                  _KartuRiwayat(setoran: _riwayat[i]),
                            ),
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

class _KartuRiwayat extends StatelessWidget {
  const _KartuRiwayat({required this.setoran});

  final Setoran setoran;

  @override
  Widget build(BuildContext context) {
    final jam = setoran.waktu;
    final waktu =
        '${jam.hour.toString().padLeft(2, '0')}:${jam.minute.toString().padLeft(2, '0')}';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.hijauMuda,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Text(setoran.emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${setoran.jumlah} ${setoran.satuan} ${setoran.barang}',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Hari ini • $waktu',
                  style: const TextStyle(fontSize: 11, color: AppTheme.abu),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: AppTheme.hijau, size: 26),
        ],
      ),
    );
  }
}
