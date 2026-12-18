import 'json_util.dart';

class Gejala {
  final int id;
  final String kode;
  final String namaGejala;
  final int kategoriId;

  const Gejala({
    required this.id,
    required this.kode,
    required this.namaGejala,
    required this.kategoriId,
  });

  factory Gejala.fromJson(Map<String, dynamic> j) => Gejala(
        id: toInt(j['id']),
        kode: (j['kode'] ?? '').toString(),
        namaGejala: (j['nama_gejala'] ?? '').toString(),
        kategoriId: toInt(j['kategori_id']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama_gejala': namaGejala,
        'kategori_id': kategoriId,
      };
}