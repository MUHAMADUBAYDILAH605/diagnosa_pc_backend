import 'package:flutter/material.dart';

import '../models/gejala.dart';
import '../models/kategori.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/fuzzy_mamdani.dart';
import '../widgets/app_parts.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/pc_illustration.dart';

class HasilScreen extends StatefulWidget {
  final Kategori kategori;
  final List<Gejala> gejalaDipilih;
  final String? frekuensi;
  final List<PenyebabNilai> penyebab;

  const HasilScreen({
    super.key,
    required this.kategori,
    required this.gejalaDipilih,
    required this.frekuensi,
    required this.penyebab,
  });

  @override
  State<HasilScreen> createState() => _HasilScreenState();
}

class _HasilScreenState extends State<HasilScreen> {
  bool _menyimpan = false;
  bool _tersimpan = false;

  Future<void> _simpan() async {
    setState(() => _menyimpan = true);
    try {
      await ApiService.simpanRiwayat(
        kategoriId: widget.kategori.id,
        gejalaIds: widget.gejalaDipilih.map((g) => g.id).toList(),
        frekuensi: widget.frekuensi ?? '',
        hasil: widget.penyebab.map((p) => p.toJsonRiwayat()).toList(),
      );
      if (!mounted) return;
      setState(() => _tersimpan = true);
      showSnack(context, 'Tersimpan di riwayat');
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.sesiHabis) {
        await AuthService.logout();
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
        return;
      }
      showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Widget _ringkasan() {
    final jumlah = widget.penyebab.length;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.kategori.namaKategori,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ditemukan $jumlah kemungkinan penyebab',
                  style: TextStyle(
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  jumlah > 1
                      ? 'Diurutkan dari yang paling mungkin.'
                      : 'Rincian dan cara memperbaikinya ada di bawah.',
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 100, height: 90, child: PcIllustration()),
        ],
      ),
    );
  }

  Widget _rincian(PenyebabNilai p) {
    final teksStyle = TextStyle(
      fontSize: 13,
      height: 1.5,
      color: AppColors.textSecondary,
    );
    final judulStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColors.text,
    );

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: 4),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: AppColors.primary,
        collapsedIconColor: AppColors.textMuted,
        title: Text(
          'Lihat perhitungan',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.primaryDark,
          ),
        ),
        children: [
          Text('Forward Chaining', style: judulStyle),
          const SizedBox(height: 2),
          Text(p.kandidat.jejak, style: teksStyle),
          const SizedBox(height: 10),
          Text('Masukan Mamdani', style: judulStyle),
          const SizedBox(height: 2),
          Text(
            'Kecocokan ${p.kecocokan.toStringAsFixed(0)}%, '
            'Frekuensi ${widget.frekuensi ?? '-'}, '
            'Dampak ${p.kerusakan.dampak}',
            style: teksStyle,
          ),
          const SizedBox(height: 10),
          Text('Aturan fuzzy yang terpicu', style: judulStyle),
          const SizedBox(height: 2),
          if (p.mamdani.terpicu.isEmpty)
            Text('Tidak ada', style: teksStyle)
          else
            for (final t in p.mamdani.terpicu)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${t.aturan.kode}: ${t.aturan.teks} '
                  '(α = ${t.alpha.toStringAsFixed(2)})',
                  style: teksStyle,
                ),
              ),
          const SizedBox(height: 10),
          Text('Defuzzifikasi (centroid)', style: judulStyle),
          const SizedBox(height: 2),
          Text(
            'Skor ${p.skor.toStringAsFixed(1)} → ${p.label}',
            style: teksStyle,
          ),
        ],
      ),
    );
  }

  Widget _kartuPenyebab(PenyebabNilai p, int urut) {
    final k = p.kerusakan;
    final utama = urut == 1;
    final cocok = (p.kecocokan / 100).clamp(0.0, 1.0).toDouble();

    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: utama ? AppColors.primary : AppColors.chip,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$urut',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: utama ? Colors.white : AppColors.text,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Pil(
                  teks: 'Kemungkinan ${p.label}',
                  warna: warnaLabel(p.label),
                  latar: warnaLabelSoft(p.label),
                ),
              ),
              const Spacer(),
              Text(
                'Skor ${p.skor.toStringAsFixed(1)}',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            k.namaKerusakan,
            style: TextStyle(
              fontSize: 22,
              height: 1.15,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.4,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: cocok,
                    minHeight: 8,
                    backgroundColor: AppColors.chip,
                    color: warnaLabel(p.label),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${p.kecocokan.toStringAsFixed(0)}% gejala cocok',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Pil(
            teks: 'Dampak ${k.dampak}',
            warna: AppColors.textSecondary,
            latar: AppColors.chip,
            icon: Icons.bolt_rounded,
          ),
          const SizedBox(height: 12),
          Text(
            k.penjelasan,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
          const Divider(height: 24),
          _rincian(p),
        ],
      ),
    );
  }

  Widget _tidakTerdeteksi() {
    return const PesanKosong(
      gambar: IlustrasiBingung(),
      judul: 'Belum bisa disimpulkan',
      pesan:
          'Gejala yang kamu pilih belum cocok dengan aturan mana pun. Coba tambah gejala lain yang kamu alami, atau bawa komputer ke teknisi.',
    );
  }

  Widget _gejalaChip(Gejala g) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.chip,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_rounded, size: 15, color: AppColors.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              g.namaGejala,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.penyebab;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil diagnosa')),
      body: Column(
        children: [
          Expanded(
            child: LebarMaks(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                children: [
                  const LangkahIndikator(aktif: 3),
                  const SizedBox(height: 16),
                  if (p.isEmpty)
                    _tidakTerdeteksi()
                  else ...[
                    _ringkasan(),
                    const SizedBox(height: 16),
                    for (var i = 0; i < p.length; i++) ...[
                      if (i > 0) const SizedBox(height: 14),
                      _kartuPenyebab(p[i], i + 1),
                    ],
                    const JudulBagian('Solusi perbaikan',
                        icon: Icons.build_outlined),
                    for (var i = 0; i < p.length; i++) ...[
                      if (i > 0) const SizedBox(height: 16),
                      if (p.length > 1)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            p[i].kerusakan.namaKerusakan,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                      LangkahSolusi(langkah: p[i].kerusakan.langkahSolusi),
                    ],
                  ],
                  const JudulBagian('Gejala yang kamu pilih',
                      icon: Icons.checklist_rounded),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.gejalaDipilih.map(_gejalaChip).toList(),
                  ),
                ],
              ),
            ),
          ),
          BarAksi(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_tersimpan)
                  PrimaryButton(
                    label: 'Lihat riwayat',
                    onPressed: () =>
                        Navigator.of(context).pushNamed('/riwayat'),
                  )
                else
                  PrimaryButton(
                    label: 'Simpan ke riwayat',
                    loading: _menyimpan,
                    onPressed: _simpan,
                  ),
                const SizedBox(height: 10),
                SecondaryButton(
                  label: 'Diagnosa lagi',
                  onPressed: () => Navigator.of(context)
                      .popUntil(ModalRoute.withName('/kategori')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class LangkahSolusi extends StatelessWidget {
  final List<String> langkah;

  const LangkahSolusi({super.key, required this.langkah});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 16, 14, 16),
      child: Column(
        children: [
          for (var i = 0; i < langkah.length; i++)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      if (i != langkah.length - 1)
                        Expanded(
                          child: Container(
                            width: 2,
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            color: AppColors.border,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 2,
                        bottom: i == langkah.length - 1 ? 0 : 16,
                      ),
                      child: Text(
                        langkah[i],
                        style: TextStyle(
                          fontSize: 14,
                          height: 1.5,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}