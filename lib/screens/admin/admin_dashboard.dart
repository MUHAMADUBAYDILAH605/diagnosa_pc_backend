import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../widgets/app_theme.dart';
import 'kelola_aturan.dart';
import 'kelola_aturan_fuzzy.dart';
import 'kelola_gejala.dart';
import 'kelola_himpunan.dart';
import 'kelola_kerusakan.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  Future<void> _keluar() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu perlu login lagi untuk memakai aplikasi.'),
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
    if (yakin != true) return;

    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  Widget _menu({
    required IconData ikon,
    required String judul,
    required String ket,
    required Widget halaman,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => halaman),
          );
        },
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(ikon, color: AppColors.primaryDark),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    judul,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    ket,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nama = (AuthService.pengguna?.nama ?? '').split(' ').first;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard pakar'),
        actions: [
          IconButton(
            tooltip: 'Riwayat semua pengguna',
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.of(context).pushNamed('/riwayat'),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _keluar,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        children: [
          Text(
            nama.isEmpty ? 'Halo, pakar' : 'Halo, $nama',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Kelola data pengetahuan dan parameter fuzzy.',
            style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              'Data pengetahuan',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          _menu(
            ikon: Icons.healing_outlined,
            judul: 'Kelola gejala',
            ket: 'Daftar gejala per kategori',
            halaman: const KelolaGejalaScreen(),
          ),
          _menu(
            ikon: Icons.build_outlined,
            judul: 'Kelola kerusakan',
            ket: 'Penyebab, solusi, dan dampaknya',
            halaman: const KelolaKerusakanScreen(),
          ),
          _menu(
            ikon: Icons.rule_outlined,
            judul: 'Aturan Forward Chaining',
            ket: 'IF gejala THEN kerusakan',
            halaman: const KelolaAturanScreen(),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              'Fuzzy Mamdani',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          _menu(
            ikon: Icons.tune,
            judul: 'Kelola himpunan',
            ket: 'Parameter a, b, c, d tiap himpunan',
            halaman: const KelolaHimpunanScreen(),
          ),
          _menu(
            ikon: Icons.account_tree_outlined,
            judul: 'Aturan fuzzy',
            ket: '27 aturan Mamdani',
            halaman: const KelolaAturanFuzzyScreen(),
          ),
        ],
      ),
    );
  }
}