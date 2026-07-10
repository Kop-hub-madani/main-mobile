import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/google_button.dart';
import 'home_page.dart';

/// Halaman Daftar — pendaftaran memakai akun Google agar tanpa mengetik.
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  bool _loading = false;

  Future<void> _daftarGoogle() async {
    setState(() => _loading = true);
    try {
      final user = await AuthService.instance.signInWithGoogle();
      if (!mounted) return;
      if (user != null) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const HomePage()),
          (route) => false,
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Google Sign-In belum dikonfigurasi. Kembali dan gunakan "Masuk sebagai Tamu" untuk demo.',
            style: TextStyle(fontSize: 16),
          ),
          backgroundColor: AppTheme.merah,
        ),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Anggota')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 24),
              Container(
                width: 110,
                height: 110,
                decoration: const BoxDecoration(
                  color: AppTheme.hijauMuda,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: const Text('📝', style: TextStyle(fontSize: 54)),
              ),
              const SizedBox(height: 24),
              const Text(
                'Gabung Koperasi',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              const Text(
                'Cukup satu kali tekan.\nTidak perlu mengetik apa pun.',
                style: TextStyle(fontSize: 18, color: AppTheme.abu),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 36),
              GoogleButton(
                label: 'Daftar dengan Google',
                loading: _loading,
                onPressed: _daftarGoogle,
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    'Sudah punya akun?',
                    style: TextStyle(fontSize: 16),
                  ),
                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text('Masuk'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
