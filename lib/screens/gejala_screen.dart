import 'dart:async';

import 'package:flutter/material.dart';

import '../models/aturan.dart';
import '../models/gejala.dart';
import '../models/kategori.dart';
import '../models/kerusakan.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../services/forward_chaining.dart';
import '../widgets/app_parts.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import 'frekuensi_screen.dart';
import 'hasil_screen.dart';

class GejalaScreen extends StatefulWidget {
  final Kategori kategori;

  const GejalaScreen({super.key, required this.kategori});

  @override
  State<GejalaScreen> createState() => _GejalaScreenState();
}

class _GejalaScreenState extends State<GejalaScreen> {
  List<Gejala> _gejala = [];
  List<Aturan> _aturan = [];
  List<Kerusakan> _kerusakan = [];
  final Set<int> _dipilih = <int>{};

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
      final id = widget.kategori.id;
      final (gejala, aturan, kerusakan) = await (
        ApiService.getGejala(kategoriId: id),
        ApiService.getAturan(kategoriId: id),
        ApiService.getKerusakan(kategoriId: id),
      ).wait;
      if (!mounted) return;
      setState(() {
        _gejala = gejala;
        _aturan = aturan;
        _kerusakan = kerusakan;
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

  void _toggle(int id) {
    setState(() {
      if (!_dipilih.remove(id)) _dipilih.add(id);
    });
  }

  void _lanjut() {
    if (_dipilih.isEmpty) {
      showSnack(context, 'Pilih minimal satu gejala', error: true);
      return;
    }

    final diagnosa = ForwardChaining.diagnosa(
      fakta: Set<int>.of(_dipilih),
      daftarAturan: _aturan,
      daftarKerusakan: _kerusakan,
    );
    final terpilih = _gejala.where((g) => _dipilih.contains(g.id)).toList();

    if (!diagnosa.terdeteksi) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => HasilScreen(
            kategori: widget.kategori,
            gejalaDipilih: terpilih,
            frekuensi: null,
            penyebab: const [],
          ),
        ),
      );
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => FrekuensiScreen(
          kategori: widget.kategori,
          gejalaDipilih: terpilih,
          diagnosa: diagnosa,
        ),
      ),
    );
  }

  Widget _kotak(bool aktif) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: aktif ? AppColors.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: aktif ? AppColors.primary : AppColors.borderInput,
          width: 2,
        ),
      ),
      child: aktif
          ? const Icon(Icons.check, size: 16, color: Colors.white)
          : null,
    );
  }

  Widget _baris(Gejala g) {
    final aktif = _dipilih.contains(g.id);
    final radius = BorderRadius.circular(14);

    return Semantics(
      checked: aktif,
      label: g.namaGejala,
      child: Container(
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
            onTap: () => _toggle(g.id),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  _kotak(aktif),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      g.namaGejala,
                      style: TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: aktif ? FontWeight.w600 : FontWeight.w500,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                ],
              ),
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
        judul: 'Gejala belum bisa dimuat',
        pesan: _error!,
        tombol: 'Coba lagi',
        onTombol: _muat,
      );
    }
    if (_gejala.isEmpty) {
      return const PesanKosong(
        gambar: IlustrasiKosong(),
        judul: 'Belum ada gejala',
        pesan: 'Kategori ini belum punya daftar gejala.',
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            children: [
              Text(
                '${_gejala.length} gejala tersedia',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              const Spacer(),
              if (_dipilih.isNotEmpty)
                TextButton(
                  onPressed: () => setState(_dipilih.clear),
                  child: const Text(
                    'Hapus pilihan',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
        ..._gejala.map(_baris),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final siap = !_loading && _error == null && _gejala.isNotEmpty;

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
                      children: [
                        const LangkahIndikator(aktif: 1),
                        const SizedBox(height: 18),
                        JudulHalaman(
                          widget.kategori.namaKategori,
                          'Centang semua gejala yang kamu alami.',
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _dipilih.isEmpty
                        ? 'Belum ada gejala dipilih'
                        : '${_dipilih.length} gejala dipilih',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  PrimaryButton(label: 'Lanjut', onPressed: _lanjut),
                ],
              ),
            ),
        ],
      ),
    );
  }
}