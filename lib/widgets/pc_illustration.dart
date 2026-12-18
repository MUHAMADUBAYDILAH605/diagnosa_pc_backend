import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'app_theme.dart';

class PcIllustration extends StatelessWidget {
  final double? height;

  const PcIllustration({super.key, this.height});

  @override
  Widget build(BuildContext context) {
    final gambar = CustomPaint(painter: _PcPainter());
    if (height == null) return SizedBox.expand(child: gambar);
    return SizedBox(height: height, width: double.infinity, child: gambar);
  }
}

class _PcPainter extends CustomPainter {
  static const _garis = Color(0xFF2A3240);
  static const _mint = Color(0xFF1F3A5F);
  static const _kuning = Color(0xFFFBBF24);

  @override
  void paint(Canvas canvas, Size size) {
    const w = 320.0;
    const h = 240.0;
    final skala = math.min(size.width / w, size.height / h);
    canvas.save();
    canvas.translate((size.width - w * skala) / 2, (size.height - h * skala) / 2);
    canvas.scale(skala);

    final isi = Paint()..style = PaintingStyle.fill;
    final tepi = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Lingkaran latar
    canvas.drawCircle(
      const Offset(160, 125),
      104,
      isi..color = AppColors.primarySoft.withAlpha(150),
    );

    // Titik hiasan
    canvas.drawCircle(const Offset(36, 64), 6, isi..color = _kuning);
    canvas.drawCircle(
      const Offset(288, 44),
      4,
      isi..color = AppColors.primary,
    );
    canvas.drawCircle(
      const Offset(298, 176),
      8,
      isi..color = AppColors.primary.withAlpha(90),
    );

    // Bodi monitor
    final bodi = RRect.fromRectAndRadius(
      const Rect.fromLTWH(70, 46, 180, 118),
      const Radius.circular(14),
    );
    canvas.drawRRect(bodi, isi..color = AppColors.surface);
    canvas.drawRRect(
      bodi,
      tepi
        ..color = _garis
        ..strokeWidth = 2,
    );

    // Layar
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(80, 56, 160, 96),
        const Radius.circular(8),
      ),
      isi..color = const Color(0xFF0E1524),
    );

    // Tiga titik di pojok layar
    canvas.drawCircle(const Offset(91, 68), 3, isi..color = _kuning);
    canvas.drawCircle(
      const Offset(101, 68),
      3,
      isi..color = const Color(0xFF60A5FA),
    );
    canvas.drawCircle(const Offset(111, 68), 3, isi..color = AppColors.primary);

    // Grafik denyut di layar
    final denyut = Path()
      ..moveTo(90, 116)
      ..lineTo(120, 116)
      ..lineTo(130, 94)
      ..lineTo(144, 136)
      ..lineTo(156, 104)
      ..lineTo(166, 116)
      ..lineTo(230, 116);
    canvas.drawPath(
      denyut,
      tepi
        ..color = AppColors.primary
        ..strokeWidth = 3,
    );

    // Kaki dan alas monitor
    canvas.drawRect(const Rect.fromLTWH(150, 164, 20, 16), isi..color = _garis);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(124, 178, 72, 8),
        const Radius.circular(4),
      ),
      isi..color = _garis,
    );

    // Keyboard
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(96, 198, 128, 18),
        const Radius.circular(6),
      ),
      isi..color = AppColors.surface,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(96, 198, 128, 18),
        const Radius.circular(6),
      ),
      tepi
        ..color = _garis
        ..strokeWidth = 1.5,
    );
    for (var i = 0; i < 8; i++) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(104.0 + i * 14, 203, 10, 3),
          const Radius.circular(1.5),
        ),
        isi..color = _mint,
      );
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(112, 209, 96, 3),
        const Radius.circular(1.5),
      ),
      isi..color = _mint,
    );

    // Kaca pembesar
    const lensa = Offset(236, 148);
    canvas.drawCircle(lensa, 26, isi..color = AppColors.surface);
    canvas.drawCircle(
      lensa,
      26,
      tepi
        ..color = _kuning
        ..strokeWidth = 7,
    );
    canvas.drawLine(
      const Offset(254, 167),
      const Offset(276, 190),
      tepi
        ..color = _kuning
        ..strokeWidth = 10,
    );

    // Tanda centang di dalam lensa
    final centang = Path()
      ..moveTo(224, 148)
      ..lineTo(233, 157)
      ..lineTo(248, 140);
    canvas.drawPath(
      centang,
      tepi
        ..color = AppColors.primary
        ..strokeWidth = 4.5,
    );

    // Lencana peringatan di pojok monitor
    const lencana = Offset(66, 54);
    canvas.drawCircle(lencana, 15, isi..color = const Color(0xFF3B2A10));
    canvas.drawCircle(
      lencana,
      15,
      tepi
        ..color = AppColors.surface
        ..strokeWidth = 3,
    );
    canvas.drawLine(
      const Offset(66, 47),
      const Offset(66, 55),
      tepi
        ..color = _kuning
        ..strokeWidth = 3.2,
    );
    canvas.drawCircle(
      const Offset(66, 62),
      2,
      isi..color = _kuning,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}