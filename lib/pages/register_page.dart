import 'package:flutter/material.dart';

import '../models/koperasi.dart';
import '../models/wilayah.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_button.dart';
import '../widgets/koperasi_picker.dart';
import '../widgets/picker_field.dart';
import '../widgets/wilayah_picker.dart';
import 'home_page.dart';

/// Halaman Daftar.
///
/// Daftar anggota baru dengan NIK + Kode Koperasi + Password, mengikuti
/// `POST /api/v1/auth/signup` (Kop-Hub Madani). Google Sign-In tetap ada
/// sebagai jalur demo lokal, belum terhubung ke backend.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _nikCtrl = TextEditingController();
  final _pekerjaanCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _konfirmasiCtrl = TextEditingController();

  Koperasi? _koperasiTerpilih;
  Wilayah? _wilayahTerpilih;
  String _jenisKelamin = 'LAKI-LAKI';
  bool _loadingDaftar = false;
  bool _loadingGoogle = false;

  @override
  void dispose() {
    _namaCtrl.dispose();
    _nikCtrl.dispose();
    _pekerjaanCtrl.dispose();
    _passwordCtrl.dispose();
    _konfirmasiCtrl.dispose();
    super.dispose();
  }

  bool get _loading => _loadingDaftar || _loadingGoogle;

  Future<void> _pilihKoperasi(ValueChanged<Koperasi?> onChanged) async {
    final hasil = await pilihKoperasi(context);
    if (hasil == null) return;
    setState(() {
      _koperasiTerpilih = hasil;
      // Wilayah sebelumnya milik koperasi lain — reset agar tidak salah kirim.
      _wilayahTerpilih = null;
    });
    onChanged(hasil);
  }

  Future<void> _pilihWilayah(ValueChanged<Wilayah?> onChanged) async {
    final koperasi = _koperasiTerpilih;
    if (koperasi == null) {
      _tampilkanPesan('Pilih koperasi terlebih dahulu');
      return;
    }
    final hasil = await pilihWilayah(context, koperasi.koperasiRef);
    if (hasil == null) return;
    setState(() => _wilayahTerpilih = hasil);
    onChanged(hasil);
  }

  Future<void> _daftar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loadingDaftar = true);
    try {
      await AuthService.instance.signup(
        koperasiRef: _koperasiTerpilih!.koperasiRef,
        nik: _nikCtrl.text.trim(),
        password: _passwordCtrl.text,
        nama: _namaCtrl.text.trim(),
        kodeWilayah: _wilayahTerpilih!.kodeWilayah,
        jenisKelamin: _jenisKelamin,
        pekerjaan: _pekerjaanCtrl.text.trim(),
      );
      if (!mounted) return;
      _keBeranda();
    } on ApiException catch (e) {
      _tampilkanPesan(e.message);
    } catch (_) {
      _tampilkanPesan('Tidak bisa terhubung ke server. Periksa koneksi Anda.');
    } finally {
      if (mounted) setState(() => _loadingDaftar = false);
    }
  }

  Future<void> _daftarGoogle() async {
    if (_loading) return;
    setState(() => _loadingGoogle = true);
    try {
      final user = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      if (user != null) _keBeranda();
    } catch (e) {
      _tampilkanPesan(
        'Google Sign-In belum dikonfigurasi. Gunakan form di atas untuk mencoba.',
      );
    } finally {
      if (mounted) setState(() => _loadingGoogle = false);
    }
  }

  void _tampilkanPesan(String pesan) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(pesan, style: const TextStyle(fontSize: 14)),
        backgroundColor: AppTheme.merah,
      ),
    );
  }

  void _keBeranda() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  Widget _pilihanJenisKelamin(String nilai, String label) {
    final terpilih = _jenisKelamin == nilai;
    return Expanded(
      child: GestureDetector(
        onTap: _loading ? null : () => setState(() => _jenisKelamin = nilai),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: terpilih ? AppTheme.merahAuth : Colors.white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: terpilih ? AppTheme.merahAuth : const Color(0xFFE0E0E0),
              width: 1.5,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: terpilih ? Colors.white : Colors.black87,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: _loading
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back),
                      style: IconButton.styleFrom(
                        foregroundColor: AppTheme.merahAuth,
                        padding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppTheme.merahAuthMuda,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.agriculture_rounded,
                        color: AppTheme.merahAuth,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Koperasi Desa',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.merahAuth,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 28),
                const Text(
                  'Daftar Anggota Baru',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Gabung koperasi hanya perlu beberapa menit.',
                  style: TextStyle(fontSize: 13, color: AppTheme.abu),
                ),
                const SizedBox(height: 24),

                AuthTextField(
                  label: 'Nama Lengkap',
                  hint: 'Masukan nama anda',
                  controller: _namaCtrl,
                  validator: (v) {
                    final nama = v?.trim() ?? '';
                    if (nama.isEmpty) return 'Nama tidak boleh kosong';
                    if (nama.length < 2) return 'Nama terlalu pendek';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'NIK',
                  hint: '16 digit sesuai KTP',
                  controller: _nikCtrl,
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    final nik = v?.trim() ?? '';
                    if (nik.isEmpty) return 'NIK tidak boleh kosong';
                    if (!RegExp(r'^\d{16}$').hasMatch(nik)) {
                      return 'NIK harus 16 digit angka';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                FormField<Koperasi>(
                  validator: (_) => _koperasiTerpilih == null
                      ? 'Pilih koperasi terlebih dahulu'
                      : null,
                  builder: (field) => PickerField(
                    label: 'Kode Koperasi',
                    hint: 'Pilih koperasi Anda',
                    selectedLabel: _koperasiTerpilih?.namaKoperasi,
                    errorText: field.errorText,
                    onTap: () => _pilihKoperasi(field.didChange),
                  ),
                ),
                const SizedBox(height: 16),
                FormField<Wilayah>(
                  key: ValueKey(_koperasiTerpilih?.koperasiRef),
                  validator: (_) => _wilayahTerpilih == null
                      ? 'Pilih wilayah terlebih dahulu'
                      : null,
                  builder: (field) => PickerField(
                    label: 'Kode Wilayah',
                    hint: _koperasiTerpilih == null
                        ? 'Pilih koperasi dahulu'
                        : 'Pilih desa/wilayah Anda',
                    selectedLabel: _wilayahTerpilih?.label,
                    enabled: _koperasiTerpilih != null,
                    errorText: field.errorText,
                    onTap: () => _pilihWilayah(field.didChange),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Jenis Kelamin',
                  style: TextStyle(fontSize: 13, color: AppTheme.abu),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _pilihanJenisKelamin('LAKI-LAKI', 'Laki-laki'),
                    const SizedBox(width: 12),
                    _pilihanJenisKelamin('PEREMPUAN', 'Perempuan'),
                  ],
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Pekerjaan',
                  hint: 'Contoh: Petani',
                  controller: _pekerjaanCtrl,
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Password',
                  hint: 'Buat Password Anda',
                  controller: _passwordCtrl,
                  isPassword: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    if (v.length < 8) return 'Minimal 8 karakter';
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Konfirmasi Password',
                  hint: 'Ulangi Password Anda',
                  controller: _konfirmasiCtrl,
                  isPassword: true,
                  validator: (v) {
                    if (v != _passwordCtrl.text) {
                      return 'Password tidak sama';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _loading ? null : _daftar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.merahAuth,
                    elevation: 0,
                  ),
                  child: _loadingDaftar
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Daftar'),
                ),
                const SizedBox(height: 20),

                Row(
                  children: const [
                    Expanded(child: Divider(color: Color(0xFFE0E0E0))),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(
                        'Atau',
                        style: TextStyle(fontSize: 13, color: AppTheme.abu),
                      ),
                    ),
                    Expanded(child: Divider(color: Color(0xFFE0E0E0))),
                  ],
                ),
                const SizedBox(height: 20),

                GoogleButton(
                  label: 'Daftar dengan Google',
                  loading: _loadingGoogle,
                  onPressed: _daftarGoogle,
                ),
                const SizedBox(height: 24),

                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Sudah punya akun? ',
                        style: TextStyle(fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: _loading
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: const Text(
                          'Masuk',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.merahAuth,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
