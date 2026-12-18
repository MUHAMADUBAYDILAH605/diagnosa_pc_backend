import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'screens/admin/admin_dashboard.dart';
import 'screens/kategori_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profil_screen.dart';
import 'screens/register_screen.dart';
import 'screens/riwayat_screen.dart';
import 'services/auth_service.dart';
import 'widgets/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  await AuthService.muatSesi();

  final prefs = await SharedPreferences.getInstance();
  final dark = prefs.getBool('mode_gelap') ?? true;
  AppColors.isDark = dark;

  runApp(const SistemPakarApp());
}

class SistemPakarApp extends StatefulWidget {
  const SistemPakarApp({super.key});

  @override
  State<SistemPakarApp> createState() => _SistemPakarAppState();
}

class _SistemPakarAppState extends State<SistemPakarApp> {
  bool _dark = AppColors.isDark;

  Future<void> _gantiTema(bool v) async {
    setState(() {
      _dark = v;
      AppColors.isDark = v;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('mode_gelap', v);
  }

  String _rutAwal() {
    if (!AuthService.sudahLogin) return '/login';
    return AuthService.isAdmin ? '/admin' : '/kategori';
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diagnosa PC',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _dark ? ThemeMode.dark : ThemeMode.light,
      initialRoute: _rutAwal(),
      routes: {
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/kategori': (_) => const KategoriScreen(),
        '/riwayat': (_) => const RiwayatScreen(),
        '/profil': (_) => ProfilScreen(
              dark: _dark,
              onGantiTema: _gantiTema,
            ),
        '/admin': (_) => const AdminDashboard(),
      },
    );
  }
}