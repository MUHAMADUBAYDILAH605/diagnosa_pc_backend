import 'json_util.dart';

/// Aturan Mamdani: IF Kecocokan x AND Frekuensi y AND Dampak z THEN Kemungkinan w
class FuzzyAturan {
  final int id;
  final String kode;
  final List<int> kondisiIds; // id himpunan untuk bagian IF
  final int hasilHimpunanId; // id himpunan untuk bagian THEN
  final String hasil; // nama himpunan hasil, mis. "Tinggi"
  final String teks; // "IF ... THEN ..." siap tampil

  const FuzzyAturan({
    required this.id,
    required this.kode,
    required this.kondisiIds,
    required this.hasilHimpunanId,
    required this.hasil,
    required this.teks,
  });

  factory FuzzyAturan.fromJson(Map<String, dynamic> j) {
    final k = j['kondisi_ids'];
    return FuzzyAturan(
      id: toInt(j['id']),
      kode: (j['kode'] ?? '').toString(),
      kondisiIds: k is List ? k.map(toInt).toList() : [],
      hasilHimpunanId: toInt(j['hasil_himpunan_id']),
      hasil: (j['hasil'] ?? '').toString(),
      teks: (j['teks'] ?? '').toString(),
    );
  }
}