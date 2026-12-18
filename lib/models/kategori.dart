import 'json_util.dart';

class Kategori {
  final int id;
  final String namaKategori;
  final String deskripsi;
  final String ikon;
  final String jenis; // 'hardware' atau 'software'

  const Kategori({
    required this.id,
    required this.namaKategori,
    required this.deskripsi,
    required this.ikon,
    required this.jenis,
  });

  bool get isHardware => jenis == 'hardware';

  factory Kategori.fromJson(Map<String, dynamic> j) => Kategori(
        id: toInt(j['id']),
        namaKategori: (j['nama_kategori'] ?? '').toString(),
        deskripsi: (j['deskripsi'] ?? '').toString(),
        ikon: (j['ikon'] ?? 'default').toString(),
        jenis: (j['jenis'] ?? 'hardware').toString(),
      );
}