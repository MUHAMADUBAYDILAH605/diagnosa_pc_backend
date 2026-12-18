import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Dasar semua ilustrasi: kanvas 320 x 240 yang otomatis diskalakan.
abstract class _Kanvas extends CustomPainter {
  const _Kanvas();

  void gambar(Canvas canvas, Paint isi, Paint tepi);

  @override
  void paint(Canvas canvas, Size size) {
    const w = 320.0;
    const h = 240.0;
    final skala = math.min(size.width / w, size.height / h);
    canvas.save();
    canvas.translate(
      (size.width - w * skala) / 2,
      (size.height - h * skala) / 2,
    );
    canvas.scale(skala);
    gambar(
      canvas,
      Paint()..style = PaintingStyle.fill,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Widget _kanvas(CustomPainter p) => SizedBox.expand(child: CustomPaint(painter: p));

/// Papan catatan + jam: dipakai untuk tampilan "belum ada data".
class IlustrasiKosong extends StatelessWidget {
  const IlustrasiKosong({super.key});

  @override
  Widget build(BuildContext context) => _kanvas(const _KosongPainter());
}

/// Awan dicoret: dipakai kalau data gagal dimuat.
class IlustrasiError extends StatelessWidget {
  const IlustrasiError({super.key});

  @override
  Widget build(BuildContext context) => _kanvas(const _ErrorPainter());
}

/// Kaca pembesar dengan tanda tanya: dipakai kalau diagnosa belum bisa disimpulkan.
class IlustrasiBingung extends StatelessWidget {
  const IlustrasiBingung({super.key});

  @override
  Widget build(BuildContext context) => _kanvas(const _BingungPainter());
}

class _KosongPainter extends _Kanvas {
  const _KosongPainter();

  @override
  void gambar(Canvas canvas, Paint isi, Paint tepi) {
    final garis = AppColors.borderInput;
    final mint = AppColors.primarySoft;
    final kuning = AppColors.warning;

    canvas.drawCircle(
      const Offset(160, 125),
      104,
      isi..color = AppColors.primarySoft,
    );
    canvas.drawCircle(const Offset(48, 70), 6, isi..color = kuning);
    canvas.drawCircle(const Offset(280, 52), 4, isi..color = AppColors.primary);
    canvas.drawCircle(
      const Offset(272, 196),
      7,
      isi..color = AppColors.primary.withAlpha(90),
    );

    final kertas = RRect.fromRectAndRadius(
      const Rect.fromLTWH(102, 44, 116, 156),
      const Radius.circular(14),
    );
    canvas.drawRRect(kertas, isi..color = AppColors.surface);
    canvas.drawRRect(
      kertas,
      tepi
        ..color = garis
        ..strokeWidth = 2,
    );

    // Penjepit
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(138, 36, 44, 22),
        const Radius.circular(8),
      ),
      isi..color = AppColors.primary,
    );

    // Garis isi catatan
    const lebar = [84.0, 64.0, 76.0, 48.0];
    for (var i = 0; i < lebar.length; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(118, 78 + i * 22.0, lebar[i], 8),
          const Radius.circular(4),
        ),
        isi..color = mint,
      );
    }

    // Jam
    const jam = Offset(216, 170);
    canvas.drawCircle(jam, 28, isi..color = AppColors.surface);
    canvas.drawCircle(
      jam,
      28,
      tepi
        ..color = kuning
        ..strokeWidth = 6,
    );
    canvas.drawLine(
      jam,
      const Offset(216, 153),
      tepi
        ..color = AppColors.text
        ..strokeWidth = 3.5,
    );
    canvas.drawLine(
      jam,
      const Offset(228, 176),
      tepi
        ..color = AppColors.text
        ..strokeWidth = 3.5,
    );
  }
}

class _ErrorPainter extends _Kanvas {
  const _ErrorPainter();

  @override
  void gambar(Canvas canvas, Paint isi, Paint tepi) {
    final garis = AppColors.borderInput;
    final kuning = AppColors.warning;

    canvas.drawCircle(
      const Offset(160, 125),
      104,
      isi..color = AppColors.primarySoft,
    );
    canvas.drawCircle(const Offset(44, 80), 6, isi..color = kuning);
    canvas.drawCircle(const Offset(282, 60), 4, isi..color = AppColors.primary);
    canvas.drawCircle(
      const Offset(276, 190),
      7,
      isi..color = AppColors.primary.withAlpha(90),
    );

    // Awan
    final awan = Path.combine(
      PathOperation.union,
      Path.combine(
        PathOperation.union,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(128, 124), radius: 26)),
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(164, 104), radius: 38)),
      ),
      Path.combine(
        PathOperation.union,
        Path()
          ..addOval(Rect.fromCircle(center: const Offset(202, 126), radius: 26)),
        Path()
          ..addRRect(
            RRect.fromRectAndRadius(
              const Rect.fromLTWH(110, 122, 118, 28),
              const Radius.circular(14),
            ),
          ),
      ),
    );
    canvas.drawPath(awan, isi..color = AppColors.surface);
    canvas.drawPath(
      awan,
      tepi
        ..color = garis
        ..strokeWidth = 2,
    );

    // Coretan
    canvas.drawLine(
      const Offset(112, 62),
      const Offset(222, 176),
      tepi
        ..color = AppColors.surface
        ..strokeWidth = 18,
    );
    canvas.drawLine(
      const Offset(112, 62),
      const Offset(222, 176),
      tepi
        ..color = AppColors.danger
        ..strokeWidth = 9,
    );
  }
}

class _BingungPainter extends _Kanvas {
  const _BingungPainter();

  @override
  void gambar(Canvas canvas, Paint isi, Paint tepi) {
    final kuning = AppColors.warning;

    canvas.drawCircle(
      const Offset(160, 125),
      104,
      isi..color = AppColors.primarySoft,
    );
    canvas.drawCircle(const Offset(50, 64), 6, isi..color = kuning);
    canvas.drawCircle(
      const Offset(284, 188),
      7,
      isi..color = AppColors.primary.withAlpha(90),
    );

    // Tanda plus kecil
    final plus = tepi
      ..color = AppColors.primary
      ..strokeWidth = 3;
    canvas.drawLine(const Offset(262, 58), const Offset(262, 72), plus);
    canvas.drawLine(const Offset(255, 65), const Offset(269, 65), plus);

    // Kaca pembesar
    const lensa = Offset(150, 112);
    canvas.drawCircle(lensa, 54, isi..color = AppColors.surface);
    canvas.drawCircle(
      lensa,
      54,
      tepi
        ..color = kuning
        ..strokeWidth = 11,
    );
    canvas.drawLine(
      const Offset(190, 152),
      const Offset(240, 202),
      tepi
        ..color = kuning
        ..strokeWidth = 18,
    );

    // Tanda tanya
    final tp = TextPainter(
      text: TextSpan(
        text: '?',
        style: TextStyle(
          fontSize: 70,
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(
      canvas,
      Offset(lensa.dx - tp.width / 2, lensa.dy - tp.height / 2),
    );
  }
}