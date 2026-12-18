import 'json_util.dart';

class Kerusakan {
  final int id;
  final String kode;
  final String namaKerusakan;
  final String penjelasan;
  final List<String> langkahSolusi;
  final int kategoriId;
  final String dampak; // 'ringan' | 'sedang' | 'berat'

  const Kerusakan({
    required this.id,
    required this.kode,
    required this.namaKerusakan,
    required this.penjelasan,
    required this.langkahSolusi,
    required this.kategoriId,
    required this.dampak,
  });

  /// Nilai dampak pada skala 0-10, jadi input variabel "Dampak ke Sistem"
  double get nilaiDampak {
    switch (dampak) {
      case 'ringan':
        return 2;
      case 'berat':
        return 9;
      default:
        return 5;
    }
  }

  factory Kerusakan.fromJson(Map<String, dynamic> j) {
    final langkah = j['langkah_solusi'];
    return Kerusakan(
      id: toInt(j['id']),
      kode: (j['kode'] ?? '').toString(),
      namaKerusakan: (j['nama_kerusakan'] ?? '').toString(),
      penjelasan: (j['penjelasan'] ?? '').toString(),
      langkahSolusi:
          langkah is List ? langkah.map((e) => e.toString()).toList() : [],
      kategoriId: toInt(j['kategori_id']),
      dampak: (j['dampak'] ?? 'sedang').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_kerusakan': namaKerusakan,
        'penjelasan': penjelasan,
        'langkah_solusi': langkahSolusi,
        'kategori_id': kategoriId,
        'dampak': dampak,
      };
}