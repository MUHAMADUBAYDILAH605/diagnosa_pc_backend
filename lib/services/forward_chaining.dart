import '../models/aturan.dart';
import '../models/gejala.dart';
import '../models/kerusakan.dart';

/// Satu kandidat penyebab dari Forward Chaining.
class KandidatPenyebab {
  final Kerusakan kerusakan;
  final Aturan aturan;

  /// Gejala di aturan yang dialami user
  final List<Gejala> cocok;

  /// Gejala di aturan yang tidak dialami user
  final List<Gejala> kurang;

  const KandidatPenyebab({
    required this.kerusakan,
    required this.aturan,
    required this.cocok,
    required this.kurang,
  });

  /// Persentase gejala aturan yang cocok (0-100). Jadi input "Kecocokan" Mamdani.
  double get kecocokan {
    final total = aturan.gejala.length;
    return total == 0 ? 0 : cocok.length / total * 100;
  }

  /// true kalau semua syarat aturan terpenuhi
  bool get penuh => kurang.isEmpty;

  /// Contoh: "R07: IF G11 AND G13 THEN RAM tidak terbaca (2 dari 3 gejala cocok)"
  String get jejak {
    final syarat = aturan.gejala.map((g) => g.kode).join(' AND ');
    return '${aturan.kode}: IF $syarat THEN ${kerusakan.namaKerusakan} '
        '(${cocok.length} dari ${aturan.gejala.length} gejala cocok)';
  }
}

class HasilDiagnosa {
  /// Kandidat penyebab, kecocokan tertinggi di depan
  final List<KandidatPenyebab> kandidat;

  const HasilDiagnosa({required this.kandidat});

  bool get terdeteksi => kandidat.isNotEmpty;

  List<String> get jejak => kandidat.map((k) => k.jejak).toList();
}

/// Mesin inferensi Forward Chaining (penalaran maju, data-driven).
///
/// Alurnya:
/// 1. Fakta awal = gejala yang dicentang user.
/// 2. Periksa setiap aturan (IF gejala-1 AND gejala-2 ... THEN kerusakan).
/// 3. Aturan yang SEMUA gejalanya ada di fakta terpicu penuh.
///    Aturan yang hanya SEBAGIAN cocok tetap jadi kandidat, karena masalah
///    komputer sering tidak pasti: gejalanya belum lengkap atau mirip penyebab lain.
/// 4. Kecocokan = gejala cocok / total gejala aturan. Kandidat ini lalu
///    dinilai tingkat kemungkinannya oleh Fuzzy Mamdani.
class ForwardChaining {
  ForwardChaining._();

  /// Kandidat dengan kecocokan di bawah batas ini dibuang.
  static const double batasKecocokan = 25;

  static HasilDiagnosa diagnosa({
    required Set<int> fakta,
    required List<Aturan> daftarAturan,
    required List<Kerusakan> daftarKerusakan,
    double batas = batasKecocokan,
  }) {
    final kerusakanById = {for (final k in daftarKerusakan) k.id: k};

    // Satu kerusakan bisa punya beberapa aturan, ambil yang paling cocok
    final terbaik = <int, KandidatPenyebab>{};

    for (final aturan in daftarAturan) {
      if (aturan.gejala.isEmpty) continue;
      final kerusakan = kerusakanById[aturan.kerusakanId];
      if (kerusakan == null) continue;

      final cocok = aturan.gejala.where((g) => fakta.contains(g.id)).toList();
      if (cocok.isEmpty) continue;
      final kurang =
          aturan.gejala.where((g) => !fakta.contains(g.id)).toList();

      final kandidat = KandidatPenyebab(
        kerusakan: kerusakan,
        aturan: aturan,
        cocok: cocok,
        kurang: kurang,
      );
      if (kandidat.kecocokan < batas) continue;

      final lama = terbaik[kerusakan.id];
      if (lama == null || kandidat.kecocokan > lama.kecocokan) {
        terbaik[kerusakan.id] = kandidat;
      }
    }

    final hasil = terbaik.values.toList()
      ..sort((a, b) {
        final banding = b.kecocokan.compareTo(a.kecocokan);
        return banding != 0
            ? banding
            : a.kerusakan.id.compareTo(b.kerusakan.id);
      });

    return HasilDiagnosa(kandidat: hasil);
  }
}