import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/user.dart';
import 'api_service.dart';

/// Menyimpan siapa yang sedang login, dan mengingatnya walau app ditutup.
class AuthService {
  AuthService._();

  static const String _kunciSesi = 'sesi_user';

  /// User yang sedang login (null kalau belum login)
  static User? pengguna;

  static bool get sudahLogin => pengguna != null;
  static bool get isAdmin => pengguna?.isAdmin ?? false;

  /// Panggil sekali di main() sebelum runApp
  static Future<void> muatSesi() async {
    final prefs = await SharedPreferences.getInstance();
    final json = prefs.getString(_kunciSesi);
    if (json == null) return;

    try {
      final user = User.fromJson(jsonDecode(json) as Map<String, dynamic>);
      pengguna = user;
      ApiService.token = user.token;
    } catch (_) {
      await prefs.remove(_kunciSesi);
    }
  }

  static Future<User> login(String email, String password) async {
    final user = await ApiService.login(email.trim().toLowerCase(), password);

    pengguna = user;
    ApiService.token = user.token;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunciSesi, jsonEncode(user.toJson()));
    return user;
  }

  static Future<void> register({
    required String nama,
    required String email,
    required String password,
  }) {
    return ApiService.register(
      nama: nama.trim(),
      email: email.trim().toLowerCase(),
      password: password,
    );
  }

  static Future<void> logout() async {
    pengguna = null;
    ApiService.token = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunciSesi);
  }
}