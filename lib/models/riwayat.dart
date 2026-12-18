import 'gejala.dart';
import 'json_util.dart';
import 'kerusakan.dart';

/// Satu kandidat penyebab beserta nilainya
class HasilRiwayat {
  final Kerusakan kerusakan;
  final double kecocokan; // 0-100 (%)
  final double skor; // 0-100, hasil Mamdani
  final String? label; // Rendah | Sedang | Tinggi

  const HasilRiwayat({
    required this.kerusakan,
    required this.kecocokan,
    required this.skor,
    required this.label,
  });

  factory HasilRiwayat.fromJson(Map<String, dynamic> j) => HasilRiwayat(
        kerusakan: Kerusakan.fromJson(j),
        kecocokan: toDouble(j['kecocokan']),
        skor: toDouble(j['skor']),
        label: j['label']?.toString(),
      );
}

class Riwayat {
  final int id;
  final int kategoriId;
  final String namaKategori;
  final String jenis;
  final String namaUser;
  final DateTime tanggal;
  final String? frekuensi;
  final List<Gejala> gejala;
  final List<HasilRiwayat> hasil;

  const Riwayat({
    required this.id,
    required this.kategoriId,
    required this.namaKategori,
    required this.jenis,
    required this.namaUser,
    required this.tanggal,
    required this.frekuensi,
    required this.gejala,
    required this.hasil,
  });

  bool get terdeteksi => hasil.isNotEmpty;

  factory Riwayat.fromJson(Map<String, dynamic> j) {
    final g = j['gejala'];
    final h = j['hasil'];
    return Riwayat(
      id: toInt(j['id']),
      kategoriId: toInt(j['kategori_id']),
      namaKategori: (j['nama_kategori'] ?? '').toString(),
      jenis: (j['jenis'] ?? '').toString(),
      namaUser: (j['nama_user'] ?? '').toString(),
      tanggal: DateTime.tryParse('${j['tanggal']}') ?? DateTime.now(),
      frekuensi: j['frekuensi']?.toString(),
      gejala: g is List
          ? g.map((e) => Gejala.fromJson(e as Map<String, dynamic>)).toList()
          : [],
      hasil: h is List
          ? h
              .map((e) => HasilRiwayat.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}