import 'package:flutter/material.dart';

import '../models/gejala.dart';
import '../models/kategori.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/forward_chaining.dart';
import '../services/fuzzy_mamdani.dart';
import '../widgets/app_parts.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import 'hasil_screen.dart';

class FrekuensiScreen extends StatefulWidget {
  final Kategori kategori;
  final List<Gejala> gejalaDipilih;
  final HasilDiagnosa diagnosa;

  const FrekuensiScreen({
    super.key,
    required this.kategori,
    required this.gejalaDipilih,
    required this.diagnosa,
  });

  @override
  State<FrekuensiScreen> createState() => _FrekuensiScreenState();
}

class _FrekuensiScreenState extends State<FrekuensiScreen> {
  static const _pilihan = <(String, String)>[
    ('Jarang', 'Hanya sesekali, beberapa kali dalam sebulan'),
    ('Sering', 'Beberapa kali dalam seminggu'),
    ('Selalu', 'Hampir setiap kali komputer dipakai'),
  ];

  FuzzyMamdani? _mesin;
  String? _dipilih;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final (variabel, aturan) = await (
        ApiService.getFuzzyVariabel(),
        ApiService.getFuzzyAturan(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _mesin = FuzzyMamdani(variabel: variabel, aturan: aturan);
      });
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.sesiHabis) {
        await AuthService.logout();
        if (!mounted) return;
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
        return;
      }
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _hitung() {
    final mesin = _mesin;
    final frekuensi = _dipilih;
    if (mesin == null) return;
    if (frekuensi == null) {
      showSnack(context, 'Pilih seberapa sering masalahnya muncul',
          error: true);
      return;
    }

    final nilai = mesin.nilaiSemua(
      kandidat: widget.diagnosa.kandidat,
      frekuensi: frekuensi,
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HasilScreen(
          kategori: widget.kategori,
          gejalaDipilih: widget.gejalaDipilih,
          frekuensi: frekuensi,
          penyebab: nilai,
        ),
      ),
    );
  }

  Widget _opsi(String nama, String ket, int level) {
    final aktif = _dipilih == nama;
    final radius = BorderRadius.circular(14);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: aktif ? AppColors.primaryTint : AppColors.surface,
        borderRadius: radius,
        border: Border.all(
          color: aktif ? AppColors.primary : AppColors.border,
          width: aktif ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: radius,
          onTap: () => setState(() => _dipilih = nama),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                _Sinyal(level: level, aktif: aktif),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        ket,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  aktif ? Icons.radio_button_checked : Icons.radio_button_off,
                  color: aktif ? AppColors.primary : AppColors.borderInput,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _isi() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return PesanKosong(
        gambar: const IlustrasiError(),
        judul: 'Data belum bisa dimuat',
        pesan: _error!,
        tombol: 'Coba lagi',
        onTombol: _muat,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Pil(
                teks: widget.kategori.namaKategori,
                warna: AppColors.primaryDark,
                latar: AppColors.primarySoft,
                icon: Icons.computer_outlined,
              ),
              Pil(
                teks: '${widget.gejalaDipilih.length} gejala dipilih',
                warna: AppColors.textSecondary,
                latar: AppColors.chip,
                icon: Icons.check_rounded,
              ),
            ],
          ),
        ),
        for (var i = 0; i < _pilihan.length; i++)
          _opsi(_pilihan[i].$1, _pilihan[i].$2, i + 1),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final siap = !_loading && _error == null;

    return Scaffold(
      appBar: AppBar(),
      body: Column(
        children: [
          Expanded(
            child: LebarMaks(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        LangkahIndikator(aktif: 2),
                        SizedBox(height: 18),
                        JudulHalaman(
                          'Seberapa sering?',
                          'Seberapa sering masalah ini muncul di komputermu?',
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: _isi()),
                ],
              ),
            ),
          ),
          if (siap)
            BarAksi(
              child: PrimaryButton(
                label: 'Hitung kemungkinan',
                onPressed: _hitung,
              ),
            ),
        ],
      ),
    );
  }
}

class _Sinyal extends StatelessWidget {
  final int level;
  final bool aktif;

  const _Sinyal({required this.level, required this.aktif});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: aktif ? AppColors.primarySoft : AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Container(
              width: 6,
              height: 8.0 + i * 6,
              decoration: BoxDecoration(
                color: i < level ? AppColors.primary : AppColors.borderInput,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}