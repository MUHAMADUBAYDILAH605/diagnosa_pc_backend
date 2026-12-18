import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../models/aturan.dart';
import '../models/fuzzy_aturan.dart';
import '../models/fuzzy_variabel.dart';
import '../models/gejala.dart';
import '../models/kategori.dart';
import '../models/kerusakan.dart';
import '../models/riwayat.dart';
import '../models/user.dart';

/// Error dari API. Pesannya sudah siap ditampilkan ke user.
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  const ApiException(this.message, [this.statusCode]);

  /// Token tidak valid atau sudah diganti (misal login di perangkat lain)
  bool get sesiHabis => statusCode == 401;

  @override
  String toString() => message;
}

/// Semua panggilan HTTP ke folder diagnosa_pc ada di sini.
class ApiService {
  ApiService._();

  /// Diisi AuthService setelah login, dikirim lewat header X-Auth-Token
  static String? token;

  static Future<dynamic> _kirim(
    String method,
    String file, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    final uri = Uri.parse('${ApiConfig.baseUrl}/$file')
        .replace(queryParameters: query);

    final headers = <String, String>{
      'Content-Type': 'application/json; charset=utf-8',
      'Accept': 'application/json',
      if (token != null && token!.isNotEmpty) 'X-Auth-Token': token!,
    };
    final payload = body == null ? null : jsonEncode(body);

    late final Map<String, dynamic> json;
    late final int status;

    try {
      final Future<http.Response> req;
      switch (method) {
        case 'POST':
          req = http.post(uri, headers: headers, body: payload);
          break;
        case 'PUT':
          req = http.put(uri, headers: headers, body: payload);
          break;
        case 'DELETE':
          req = http.delete(uri, headers: headers);
          break;
        default:
          req = http.get(uri, headers: headers);
      }

      final res = await req.timeout(ApiConfig.timeout);
      status = res.statusCode;

      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Respon bukan objek JSON');
      }
      json = decoded;
    } on TimeoutException {
      throw const ApiException(
          'Server tidak merespon. Pastikan Laragon menyala.');
    } on FormatException {
      throw const ApiException(
          'Respon server tidak valid. Cek error di file PHP-nya.');
    } catch (_) {
      throw const ApiException(
          'Tidak bisa terhubung ke server. Pastikan Laragon menyala dan alamat di api_config.dart benar.');
    }

    if (json['success'] != true) {
      throw ApiException(
        (json['message'] ?? 'Terjadi kesalahan').toString(),
        status,
      );
    }
    return json['data'];
  }

  static List<T> _daftar<T>(
    dynamic data,
    T Function(Map<String, dynamic>) dari,
  ) {
    if (data is! List) return [];
    return data.map((e) => dari(e as Map<String, dynamic>)).toList();
  }

  // ---------------------------------------------------------------- Akun

  static Future<User> login(String email, String password) async {
    final data = await _kirim('POST', 'login.php', body: {
      'email': email,
      'password': password,
    });
    return User.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    await _kirim('POST', 'register.php', body: {
      'nama': nama,
      'email': email,
      'password': password,
    });
  }

  // ------------------------------------------------------------ Kategori

  /// jenis: 'hardware' atau 'software'. Kosong = semua.
  static Future<List<Kategori>> getKategori({String? jenis}) async {
    final data = await _kirim(
      'GET',
      'kategori.php',
      query: jenis == null ? null : {'jenis': jenis},
    );
    return _daftar(data, Kategori.fromJson);
  }

  // -------------------------------------------------------------- Gejala

  static Future<List<Gejala>> getGejala({int? kategoriId}) async {
    final data = await _kirim(
      'GET',
      'gejala.php',
      query: kategoriId == null ? null : {'kategori_id': '$kategoriId'},
    );
    return _daftar(data, Gejala.fromJson);
  }

  static Future<Gejala> tambahGejala({
    required String namaGejala,
    required int kategoriId,
  }) async {
    final data = await _kirim('POST', 'gejala.php', body: {
      'nama_gejala': namaGejala,
      'kategori_id': kategoriId,
    });
    return Gejala.fromJson(data as Map<String, dynamic>);
  }

  static Future<Gejala> ubahGejala(Gejala gejala) async {
    final data = await _kirim('PUT', 'gejala.php', body: gejala.toJson());
    return Gejala.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> hapusGejala(int id) async {
    await _kirim('DELETE', 'gejala.php', query: {'id': '$id'});
  }

  // ----------------------------------------------------------- Kerusakan

  static Future<List<Kerusakan>> getKerusakan({int? kategoriId}) async {
    final data = await _kirim(
      'GET',
      'kerusakan.php',
      query: kategoriId == null ? null : {'kategori_id': '$kategoriId'},
    );
    return _daftar(data, Kerusakan.fromJson);
  }

  static Future<Kerusakan> tambahKerusakan(Kerusakan kerusakan) async {
    final data =
        await _kirim('POST', 'kerusakan.php', body: kerusakan.toJson());
    return Kerusakan.fromJson(data as Map<String, dynamic>);
  }

  static Future<Kerusakan> ubahKerusakan(Kerusakan kerusakan) async {
    final data =
        await _kirim('PUT', 'kerusakan.php', body: kerusakan.toJson());
    return Kerusakan.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> hapusKerusakan(int id) async {
    await _kirim('DELETE', 'kerusakan.php', query: {'id': '$id'});
  }

  // ------------------------------------------- Aturan Forward Chaining

  static Future<List<Aturan>> getAturan({int? kategoriId}) async {
    final data = await _kirim(
      'GET',
      'aturan.php',
      query: kategoriId == null ? null : {'kategori_id': '$kategoriId'},
    );
    return _daftar(data, Aturan.fromJson);
  }

  static Future<Aturan> tambahAturan({
    required int kerusakanId,
    required List<int> gejalaIds,
  }) async {
    final data = await _kirim('POST', 'aturan.php', body: {
      'kerusakan_id': kerusakanId,
      'gejala_ids': gejalaIds,
    });
    return Aturan.fromJson(data as Map<String, dynamic>);
  }

  static Future<Aturan> ubahAturan({
    required int id,
    required int kerusakanId,
    required List<int> gejalaIds,
  }) async {
    final data = await _kirim('PUT', 'aturan.php', body: {
      'id': id,
      'kerusakan_id': kerusakanId,
      'gejala_ids': gejalaIds,
    });
    return Aturan.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> hapusAturan(int id) async {
    await _kirim('DELETE', 'aturan.php', query: {'id': '$id'});
  }

  // ------------------------------------------------------- Fuzzy Mamdani

  /// Variabel input/output beserta himpunannya.
  static Future<List<FuzzyVariabel>> getFuzzyVariabel() async {
    final data = await _kirim('GET', 'fuzzy_variabel.php');
    return _daftar(data, FuzzyVariabel.fromJson);
  }

  /// Admin: ubah parameter a, b, c, d beberapa himpunan sekaligus.
  static Future<void> ubahHimpunan(List<FuzzyHimpunan> daftar) async {
    await _kirim('PUT', 'fuzzy_variabel.php', body: {
      'himpunan': daftar.map((h) => h.toJson()).toList(),
    });
  }

  static Future<List<FuzzyAturan>> getFuzzyAturan() async {
    final data = await _kirim('GET', 'fuzzy_aturan.php');
    return _daftar(data, FuzzyAturan.fromJson);
  }

  static Future<FuzzyAturan> tambahFuzzyAturan({
    required List<int> kondisiIds,
    required int hasilHimpunanId,
  }) async {
    final data = await _kirim('POST', 'fuzzy_aturan.php', body: {
      'kondisi_ids': kondisiIds,
      'hasil_himpunan_id': hasilHimpunanId,
    });
    return FuzzyAturan.fromJson(data as Map<String, dynamic>);
  }

  static Future<FuzzyAturan> ubahFuzzyAturan({
    required int id,
    required List<int> kondisiIds,
    required int hasilHimpunanId,
  }) async {
    final data = await _kirim('PUT', 'fuzzy_aturan.php', body: {
      'id': id,
      'kondisi_ids': kondisiIds,
      'hasil_himpunan_id': hasilHimpunanId,
    });
    return FuzzyAturan.fromJson(data as Map<String, dynamic>);
  }

  static Future<void> hapusFuzzyAturan(int id) async {
    await _kirim('DELETE', 'fuzzy_aturan.php', query: {'id': '$id'});
  }

  // ------------------------------------------------------------- Riwayat

  /// User melihat riwayat miliknya, admin melihat semua.
  static Future<List<Riwayat>> getRiwayat() async {
    final data = await _kirim('GET', 'riwayat.php');
    return _daftar(data, Riwayat.fromJson);
  }

  /// hasil: satu item per kandidat penyebab:
  /// {kerusakan_id, kecocokan, skor, label}. Boleh kosong kalau tidak ada kandidat.
  /// Mengembalikan id riwayat yang baru dibuat.
  static Future<int> simpanRiwayat({
    required int kategoriId,
    required List<int> gejalaIds,
    required String frekuensi,
    required List<Map<String, dynamic>> hasil,
  }) async {
    final data = await _kirim('POST', 'riwayat.php', body: {
      'kategori_id': kategoriId,
      'gejala_ids': gejalaIds,
      'frekuensi': frekuensi,
      'hasil': hasil,
    });
    return int.tryParse('${(data as Map<String, dynamic>)['id']}') ?? 0;
  }

  static Future<void> hapusRiwayat(int id) async {
    await _kirim('DELETE', 'riwayat.php', query: {'id': '$id'});
  }
}