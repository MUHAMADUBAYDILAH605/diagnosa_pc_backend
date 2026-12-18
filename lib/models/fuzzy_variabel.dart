import 'json_util.dart';

/// Satu himpunan fuzzy berbentuk trapesium (a, b, c, d).
/// Segitiga = trapesium dengan b == c.
class FuzzyHimpunan {
  final int id;
  final int variabelId;
  final String nama;
  final int urutan;
  final double a, b, c, d;

  const FuzzyHimpunan({
    required this.id,
    required this.variabelId,
    required this.nama,
    required this.urutan,
    required this.a,
    required this.b,
    required this.c,
    required this.d,
  });

  /// Derajat keanggotaan x pada himpunan ini (0 sampai 1)
  double keanggotaan(double x) {
    if (x < a || x > d) return 0;
    if (x >= b && x <= c) return 1;
    if (x < b) return b == a ? 1 : (x - a) / (b - a);
    return d == c ? 1 : (d - x) / (d - c);
  }

  factory FuzzyHimpunan.fromJson(Map<String, dynamic> j) => FuzzyHimpunan(
        id: toInt(j['id']),
        variabelId: toInt(j['variabel_id']),
        nama: (j['nama'] ?? '').toString(),
        urutan: toInt(j['urutan']),
        a: toDouble(j['a']),
        b: toDouble(j['b']),
        c: toDouble(j['c']),
        d: toDouble(j['d']),
      );

  Map<String, dynamic> toJson() => {'id': id, 'a': a, 'b': b, 'c': c, 'd': d};
}

class FuzzyVariabel {
  final int id;
  final String kode;
  final String nama;
  final String jenis; // 'input' | 'output'
  final String satuan;
  final double batasMin;
  final double batasMaks;
  final List<FuzzyHimpunan> himpunan;

  const FuzzyVariabel({
    required this.id,
    required this.kode,
    required this.nama,
    required this.jenis,
    required this.satuan,
    required this.batasMin,
    required this.batasMaks,
    required this.himpunan,
  });

  bool get isOutput => jenis == 'output';

  factory FuzzyVariabel.fromJson(Map<String, dynamic> j) {
    final h = j['himpunan'];
    return FuzzyVariabel(
      id: toInt(j['id']),
      kode: (j['kode'] ?? '').toString(),
      nama: (j['nama'] ?? '').toString(),
      jenis: (j['jenis'] ?? 'input').toString(),
      satuan: (j['satuan'] ?? '').toString(),
      batasMin: toDouble(j['batas_min']),
      batasMaks: toDouble(j['batas_maks']),
      himpunan: h is List
          ? h
              .map((e) => FuzzyHimpunan.fromJson(e as Map<String, dynamic>))
              .toList()
          : [],
    );
  }
}