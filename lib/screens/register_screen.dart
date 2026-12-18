import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/app_theme.dart';
import '../widgets/auth_shell.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _namaC = TextEditingController();
  final _emailC = TextEditingController();
  final _passwordC = TextEditingController();
  final _ulangiC = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _namaC.dispose();
    _emailC.dispose();
    _passwordC.dispose();
    _ulangiC.dispose();
    super.dispose();
  }

  Future<void> _daftar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);
    try {
      await AuthService.register(
        nama: _namaC.text,
        email: _emailC.text,
        password: _passwordC.text,
      );
      if (!mounted) return;
      showSnack(context, 'Akun berhasil dibuat, silakan login');
      Navigator.of(context).pop();
    } on ApiException catch (e) {
      if (mounted) showSnack(context, e.message, error: true);
    } catch (_) {
      if (mounted) {
        showSnack(context, 'Terjadi kesalahan, coba lagi', error: true);
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Buat akun',
      subtitle: 'Riwayat diagnosa tersimpan di akunmu.',
      heroHeight: 190,
      onBack: () => Navigator.of(context).pop(),
      footer: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            'Sudah punya akun? ',
            style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(
              'Masuk',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTextField(
              controller: _namaC,
              label: 'Nama lengkap',
              hint: 'Nama kamu',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _emailC,
              label: 'Email',
              hint: 'nama@email.com',
              icon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (v) {
                final email = (v ?? '').trim();
                if (email.isEmpty) return 'Email wajib diisi';
                if (!email.contains('@') || !email.contains('.')) {
                  return 'Format email tidak valid';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _passwordC,
              label: 'Password',
              hint: 'Minimal 6 karakter',
              icon: Icons.lock_outline_rounded,
              password: true,
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.length < 6)
                  ? 'Password minimal 6 karakter'
                  : null,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _ulangiC,
              label: 'Ulangi password',
              hint: 'Ketik ulang password',
              icon: Icons.lock_outline_rounded,
              password: true,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _daftar(),
              validator: (v) =>
                  v != _passwordC.text ? 'Password tidak sama' : null,
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: 'Daftar',
              loading: _loading,
              onPressed: _daftar,
            ),
          ],
        ),
      ),
    );
  }
}