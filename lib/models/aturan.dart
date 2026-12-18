import 'gejala.dart';
import 'json_util.dart';

/// Aturan Forward Chaining: IF gejala-1 AND gejala-2 ... THEN kerusakan
class Aturan {
  final int id;
  final String kode;
  final int kerusakanId;
  final String namaKerusakan;
  final List<Gejala> gejala;

  const Aturan({
    required this.id,
    required this.kode,
    required this.kerusakanId,
    required this.namaKerusakan,
    required this.gejala,
  });

  List<int> get gejalaIds => gejala.map((g) => g.id).toList();

  factory Aturan.fromJson(Map<String, dynamic> j) {
    final g = j['gejala'];
    return Aturan(
      id: toInt(j['id']),
      kode: (j['kode'] ?? '').toString(),
      kerusakanId: toInt(j['kerusakan_id']),
      namaKerusakan: (j['nama_kerusakan'] ?? '').toString(),
      gejala: g is List
          ? g.map((e) => Gejala.fromJson(e as Map<String, dynamic>)).toList()
          : [],
    );
  }
}