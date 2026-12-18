import '../models/fuzzy_aturan.dart';
import '../models/fuzzy_variabel.dart';
import '../models/kerusakan.dart';
import 'forward_chaining.dart';

/// Aturan fuzzy yang terpicu beserta kekuatannya (α-predikat).
class AturanTerpicu {
  final FuzzyAturan aturan;
  final double alpha;
  final FuzzyHimpunan hasil;

  const AturanTerpicu(this.aturan, this.alpha, this.hasil);
}

class HasilMamdani {
  /// Skor kemungkinan 0-100 (hasil centroid)
  final double skor;

  /// Rendah | Sedang | Tinggi
  final String label;

  /// Aturan dengan α > 0, bisa ditampilkan sebagai alasan
  final List<AturanTerpicu> terpicu;

  const HasilMamdani({
    required this.skor,
    required this.label,
    required this.terpicu,
  });
}

/// Satu kandidat penyebab beserta nilai kemungkinannya.
class PenyebabNilai {
  final KandidatPenyebab kandidat;
  final HasilMamdani mamdani;

  const PenyebabNilai(this.kandidat, this.mamdani);

  Kerusakan get kerusakan => kandidat.kerusakan;
  double get kecocokan => kandidat.kecocokan;
  double get skor => mamdani.skor;
  String get label => mamdani.label;

  Map<String, dynamic> toJsonRiwayat() => {
        'kerusakan_id': kerusakan.id,
        'kecocokan': kecocokan,
        'skor': skor,
        'label': label,
      };
}

/// Mesin inferensi Fuzzy Mamdani.
///
/// 1. Fuzzifikasi: nilai input diubah jadi derajat keanggotaan tiap himpunan.
/// 2. Inferensi: operator AND = MIN, menghasilkan α-predikat tiap aturan.
/// 3. Komposisi: output tiap aturan dipotong di α, digabung dengan MAX.
/// 4. Defuzzifikasi: titik pusat (centroid) daerah hasil gabungan.
class FuzzyMamdani {
  /// Pilihan frekuensi di layar dan nilainya pada skala 0-10.
  static const Map<String, double> nilaiFrekuensi = {
    'Jarang': 2,
    'Sering': 5,
    'Selalu': 9,
  };

  final List<FuzzyAturan> aturan;
  final FuzzyVariabel _output;
  final double resolusi;

  final Map<int, FuzzyHimpunan> _himpunan = {};
  final Map<int, String> _kodeVariabel = {};

  FuzzyMamdani({
    required List<FuzzyVariabel> variabel,
    required this.aturan,
    this.resolusi = 1,
  }) : _output = variabel.firstWhere((v) => v.isOutput) {
    for (final v in variabel) {
      for (final h in v.himpunan) {
        _himpunan[h.id] = h;
        _kodeVariabel[h.id] = v.kode;
      }
    }
  }

  /// Hitung skor kemungkinan satu kandidat.
  /// kecocokan 0-100, frekuensi dan dampak 0-10.
  HasilMamdani hitung({
    required double kecocokan,
    required double frekuensi,
    required double dampak,
  }) {
    final nilai = <String, double>{
      'kecocokan': kecocokan,
      'frekuensi': frekuensi,
      'dampak': dampak,
    };

    // Langkah 1 dan 2: fuzzifikasi + α-predikat (MIN)
    final terpicu = <AturanTerpicu>[];
    for (final a in aturan) {
      final hasil = _himpunan[a.hasilHimpunanId];
      if (hasil == null || a.kondisiIds.isEmpty) continue;

      var alpha = 1.0;
      for (final id in a.kondisiIds) {
        final h = _himpunan[id];
        final x = nilai[_kodeVariabel[id]];
        if (h == null || x == null) {
          alpha = 0;
          break;
        }
        final mu = h.keanggotaan(x);
        if (mu < alpha) alpha = mu;
      }
      if (alpha > 0) terpicu.add(AturanTerpicu(a, alpha, hasil));
    }

    // Langkah 3 dan 4: komposisi MAX lalu centroid
    var jumlahXMu = 0.0;
    var jumlahMu = 0.0;
    for (var x = _output.batasMin;
        x <= _output.batasMaks + 1e-9;
        x += resolusi) {
      var mu = 0.0;
      for (final t in terpicu) {
        final m = t.hasil.keanggotaan(x);
        final terpotong = m < t.alpha ? m : t.alpha;
        if (terpotong > mu) mu = terpotong;
      }
      jumlahXMu += x * mu;
      jumlahMu += mu;
    }
    final skor = jumlahMu == 0 ? 0.0 : jumlahXMu / jumlahMu;

    return HasilMamdani(
      skor: skor,
      label: _labelUntuk(skor),
      terpicu: terpicu,
    );
  }

  /// Label = himpunan output dengan keanggotaan terbesar di titik skor.
  String _labelUntuk(double skor) {
    var terbaik = '';
    var tertinggi = -1.0;
    for (final h in _output.himpunan) {
      final mu = h.keanggotaan(skor);
      if (mu > tertinggi) {
        tertinggi = mu;
        terbaik = h.nama;
      }
    }
    return terbaik;
  }

  /// Nilai semua kandidat hasil Forward Chaining, skor tertinggi di depan.
  List<PenyebabNilai> nilaiSemua({
    required List<KandidatPenyebab> kandidat,
    required String frekuensi,
  }) {
    final f = nilaiFrekuensi[frekuensi] ?? 5;
    final hasil = kandidat
        .map((k) => PenyebabNilai(
              k,
              hitung(
                kecocokan: k.kecocokan,
                frekuensi: f,
                dampak: k.kerusakan.nilaiDampak,
              ),
            ))
        .toList()
      ..sort((a, b) {
        final banding = b.skor.compareTo(a.skor);
        return banding != 0 ? banding : b.kecocokan.compareTo(a.kecocokan);
      });
    return hasil;
  }
}