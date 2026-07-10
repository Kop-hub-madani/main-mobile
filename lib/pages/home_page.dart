import 'package:flutter/material.dart';

import '../models/setoran.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import 'report/voice_input_page.dart';
import 'settings_page.dart';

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



  @override
  Widget build(BuildContext context) {
    final user = AuthService.instance.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.krem,
      body: SafeArea(
        child: Stack(
          children: [
            // Konten utama di latar belakang
            Column(
              children: [
                // Kepala halaman: salam + nama + tombol pengaturan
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
                            ? const Icon(
                                Icons.person_rounded,
                                size: 24,
                                color: AppTheme.hijau,
                              )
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
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (_) => const SettingsPage()),
                          );
                        },
                        icon: const Icon(
                          Icons.settings_outlined,
                          color: Colors.white,
                          size: 24,
                        ),
                        tooltip: 'Pengaturan',
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Ringkasan Statistik (Koperasi & Barang Diinput)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: Row(
                    children: [
                      // Kartu Informasi Koperasi
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: AppTheme.hijauMuda,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.storefront_rounded,
                                  color: AppTheme.hijau,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                user?.koperasi ?? 'KUD Tani Makmur',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Koperasi Saya',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.abu,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Kartu Barang Diinput
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: const Color(0xFFEEEEEE)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFFFF3E0),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.inventory_2_rounded,
                                  color: Color(0xFFFF8F00),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                '${_riwayat.length} Item',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Barang Diinput',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.abu,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Tombol Lapor Setoran dengan Suara (Pill Orange bergaya "Latihan berbicara")
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 22),
                  child: ElevatedButton(
                    onPressed: _laporSetoran,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFF9100), // Orange terang premium
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28), // Pill/Stadium Shape
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(
                          Icons.mic_none_rounded,
                          color: Colors.white,
                          size: 22,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Lapor Setoran Suara',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 6),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Colors.white70,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                const Text(
                  'Tekan tombol, lalu ucapkan setoran Anda',
                  style: TextStyle(fontSize: 12, color: AppTheme.abu),
                ),
              ],
            ),

            // Draggable Bottom Sheet untuk Riwayat Setoran
            DraggableScrollableSheet(
              initialChildSize: 0.38, // Tinggi awal sheet
              minChildSize: 0.20,     // Tinggi minimal saat dikecilkan
              maxChildSize: 0.88,     // Tinggi maksimal saat di-swipe ke atas
              builder: (BuildContext context, ScrollController scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: [
                      BoxShadow(color: Color(0x14000000), blurRadius: 16, spreadRadius: 2),
                    ],
                  ),
                  child: CustomScrollView(
                    controller: scrollController,
                    slivers: [
                      // Handle bar & Judul
                      SliverToBoxAdapter(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 10),
                            Center(
                              child: Container(
                                width: 44,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 22),
                              child: Row(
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
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),

                      // Daftar Riwayat atau Halaman Kosong
                      _riwayat.isEmpty
                          ? const SliverFillRemaining(
                              hasScrollBody: false,
                              child: Center(
                                child: Text(
                                  'Belum ada setoran.\nTekan tombol Lapor Setoran di atas!',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppTheme.abu,
                                    height: 1.5,
                                  ),
                                ),
                              ),
                            )
                          : SliverPadding(
                              padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
                              sliver: SliverList(
                                delegate: SliverChildBuilderDelegate(
                                  (context, i) {
                                    return Padding(
                                      padding: const EdgeInsets.only(bottom: 10),
                                      child: _KartuRiwayat(setoran: _riwayat[i]),
                                    );
                                  },
                                  childCount: _riwayat.length,
                                ),
                              ),
                            ),
                    ],
                  ),
                );
              },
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
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              setoran.emoji,
              style: const TextStyle(fontSize: 20),
            ),
          ),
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
