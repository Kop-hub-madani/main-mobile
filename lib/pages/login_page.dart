import 'package:flutter/material.dart';

import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/google_button.dart';
import 'home_page.dart';
import 'register_page.dart';

/// Halaman Masuk.
///
/// Masuk dengan NIK + Kode Koperasi + Password (API Kop-Hub Madani).
/// Google Sign-In & mode tamu tetap ada sebagai jalur demo lokal, belum
/// terhubung ke backend (backend hanya mendukung NIK+koperasi+password).
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nikCtrl = TextEditingController();
  final _koperasiRefCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _loadingMasuk = false;
  bool _loadingGoogle = false;

  @override
  void dispose() {
    _nikCtrl.dispose();
    _koperasiRefCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _loadingMasuk = true);
    try {
      await AuthService.instance.login(
        nik: _nikCtrl.text.trim(),
        password: _passwordCtrl.text,
        koperasiRef: _koperasiRefCtrl.text.trim().toUpperCase(),
      );
      if (!mounted) return;
      _keBeranda();
    } on ApiException catch (e) {
      _tampilkanPesan(e.message);
    } catch (_) {
      _tampilkanPesan('Tidak bisa terhubung ke server. Periksa koneksi Anda.');
    } finally {
      if (mounted) setState(() => _loadingMasuk = false);
    }
  }

  Future<void> _masukGoogle() async {
    if (_loading) return;
    setState(() => _loadingGoogle = true);
    try {
      final user = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      if (user != null) {
        _keBeranda();
      }
    } catch (e) {
      _tampilkanPesan(
        'Google Sign-In belum dikonfigurasi. Gunakan NIK/Password atau '
        'daftar dulu untuk mencoba.',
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

  void _lupaPassword() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Lupa Password'),
        content: const Text(
          'Fitur pemulihan password akan segera hadir. '
          'Sementara ini, hubungi pengurus koperasi Anda.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _keBeranda() {
    Navigator.of(
      context,
    ).pushReplacement(MaterialPageRoute(builder: (_) => const HomePage()));
  }

  bool get _loading => _loadingMasuk || _loadingGoogle;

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
                // Logo & nama aplikasi
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: const BoxDecoration(
                        color: AppTheme.merahAuthMuda,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.agriculture_rounded,
                        color: AppTheme.merahAuth,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Koperasi Desa',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.merahAuth,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                const Text(
                  'Masuk ke Akun Anda',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Lapor setoran koperasi Anda cukup dengan suara.',
                  style: TextStyle(fontSize: 13, color: AppTheme.abu),
                ),
                const SizedBox(height: 28),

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
                AuthTextField(
                  label: 'Kode Koperasi',
                  hint: 'Contoh: KOP-78408FE6FFA4',
                  controller: _koperasiRefCtrl,
                  validator: (v) {
                    final ref = v?.trim().toUpperCase() ?? '';
                    if (ref.isEmpty) return 'Kode koperasi tidak boleh kosong';
                    if (!RegExp(r'^KOP-[A-Z0-9]+$').hasMatch(ref)) {
                      return 'Format kode koperasi tidak valid';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                AuthTextField(
                  label: 'Password',
                  hint: 'Masukkan Password Anda',
                  controller: _passwordCtrl,
                  isPassword: true,
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Password tidak boleh kosong';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _loading ? null : _lupaPassword,
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.merahAuth,
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text('Lupa password?'),
                  ),
                ),
                const SizedBox(height: 24),

                ElevatedButton(
                  onPressed: _loading ? null : _masuk,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.merahAuth,
                    elevation: 0,
                  ),
                  child: _loadingMasuk
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Login'),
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
                  label: 'Sign in with Google',
                  loading: _loadingGoogle,
                  onPressed: _masukGoogle,
                ),
                const SizedBox(height: 24),

                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Belum punya akun? ',
                        style: TextStyle(fontSize: 13),
                      ),
                      GestureDetector(
                        onTap: _loading
                            ? null
                            : () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => const RegisterPage(),
                                ),
                              ),
                        child: const Text(
                          'Daftar di sini',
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
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: _loading
                        ? null
                        : () {
                            AuthService.instance.signInAsGuest();
                            _keBeranda();
                          },
                    style: TextButton.styleFrom(foregroundColor: AppTheme.abu),
                    child: const Text(
                      'Lewati, masuk sebagai tamu',
                      style: TextStyle(fontSize: 12),
                    ),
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
