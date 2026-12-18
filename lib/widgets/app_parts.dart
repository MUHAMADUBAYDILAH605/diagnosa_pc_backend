import 'package:flutter/material.dart';

import 'app_theme.dart';

/// Membatasi lebar isi supaya tetap enak dilihat di web/desktop.
class LebarMaks extends StatelessWidget {
  final Widget child;
  final double maxWidth;

  const LebarMaks({super.key, required this.child, this.maxWidth = 720});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}

/// Judul halaman besar + keterangan di bawahnya.
class JudulHalaman extends StatelessWidget {
  final String judul;
  final String keterangan;

  const JudulHalaman(this.judul, this.keterangan, {super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          judul,
          style: TextStyle(
            fontSize: 26,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          keterangan,
          style: TextStyle(
            fontSize: 15,
            height: 1.5,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }
}

/// Judul bagian di dalam halaman, dengan ikon kecil di kirinya.
class JudulBagian extends StatelessWidget {
  final String teks;
  final IconData? icon;
  final EdgeInsetsGeometry padding;

  const JudulBagian(
    this.teks, {
    super.key,
    this.icon,
    this.padding = const EdgeInsets.only(top: 24, bottom: 12),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: AppColors.primary),
            const SizedBox(width: 8),
          ],
          Text(
            teks,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}

/// Bilah tombol di bawah layar.
class BarAksi extends StatelessWidget {
  final Widget child;

  const BarAksi({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// Label kecil membulat.
class Pil extends StatelessWidget {
  final String teks;
  final Color warna;
  final Color latar;
  final IconData? icon;

  const Pil({
    super.key,
    required this.teks,
    required this.warna,
    required this.latar,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: latar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: warna),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              teks,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: warna,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tampilan tengah layar: ilustrasi + judul + keterangan + tombol.
class PesanKosong extends StatelessWidget {
  final Widget gambar;
  final String judul;
  final String pesan;
  final String? tombol;
  final VoidCallback? onTombol;

  const PesanKosong({
    super.key,
    required this.gambar,
    required this.judul,
    required this.pesan,
    this.tombol,
    this.onTombol,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(width: 220, height: 165, child: gambar),
            const SizedBox(height: 24),
            Text(
              judul,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              pesan,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
            if (tombol != null) ...[
              const SizedBox(height: 24),
              SizedBox(
                width: 200,
                child: PrimaryButton(label: tombol!, onPressed: onTombol),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Penunjuk langkah: Gejala > Frekuensi > Hasil.
class LangkahIndikator extends StatelessWidget {
  final int aktif;

  const LangkahIndikator({super.key, required this.aktif});

  static const _nama = ['Gejala', 'Frekuensi', 'Hasil'];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < _nama.length; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 4,
                  decoration: BoxDecoration(
                    color: i < aktif ? AppColors.primary : AppColors.chip,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  _nama[i],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight:
                        i + 1 == aktif ? FontWeight.w700 : FontWeight.w500,
                    color: i < aktif ? AppColors.text : AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}