import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/riwayat.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/app_parts.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import 'hasil_screen.dart' show LangkahSolusi;

final DateFormat _formatTanggal = DateFormat('d MMM yyyy, HH:mm', 'id_ID');

class RiwayatScreen extends StatefulWidget {
  const RiwayatScreen({super.key});

  @override
  State<RiwayatScreen> createState() => _RiwayatScreenState();
}

class _RiwayatScreenState extends State<RiwayatScreen> {
  List<Riwayat> _data = [];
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
      final data = await ApiService.getRiwayat();
      if (!mounted) return;
      setState(() => _data = data);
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

  Future<void> _buka(Riwayat r) async {
    final dihapus = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => RiwayatDetailScreen(riwayat: r)),
    );
    if (dihapus == true) _muat();
  }

  Widget _chipHasil(HasilRiwayat h) {
    return Pil(
      teks: h.label == null
          ? h.kerusakan.namaKerusakan
          : '${h.kerusakan.namaKerusakan} · ${h.label}',
      warna: warnaLabel(h.label),
      latar: warnaLabelSoft(h.label),
    );
  }

  Widget _kartu(Riwayat r) {
    final admin = AuthService.isAdmin;

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        padding: const EdgeInsets.all(14),
        onTap: () => _buka(r),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.computer_outlined,
                    size: 20,
                    color: AppColors.primaryDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        r.namaKategori,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _formatTanggal.format(r.tanggal),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      if (admin) ...[
                        const SizedBox(height: 2),
                        Text(
                          'Oleh ${r.namaUser}',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.textMuted,
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (r.terdeteksi)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: r.hasil.map(_chipHasil).toList(),
              )
            else
              Text(
                'Belum bisa disimpulkan',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
          ],
        ),
      ),
    );
  }

  Widget _isi() {
    if (_loading && _data.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null && _data.isEmpty) {
      return PesanKosong(
        gambar: const IlustrasiError(),
        judul: 'Riwayat belum bisa dimuat',
        pesan: _error!,
        tombol: 'Coba lagi',
        onTombol: _muat,
      );
    }
    if (_data.isEmpty) {
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: const [
          SizedBox(height: 48),
          PesanKosong(
            gambar: IlustrasiKosong(),
            judul: 'Belum ada riwayat',
            pesan: 'Hasil diagnosa yang kamu simpan muncul di sini.',
          ),
        ],
      );
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: _data.map(_kartu).toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AuthService.isAdmin
            ? 'Riwayat semua pengguna'
            : 'Riwayat diagnosa'),
      ),
      body: RefreshIndicator(
        onRefresh: _muat,
        child: LebarMaks(child: _isi()),
      ),
    );
  }
}

class RiwayatDetailScreen extends StatefulWidget {
  final Riwayat riwayat;

  const RiwayatDetailScreen({super.key, required this.riwayat});

  @override
  State<RiwayatDetailScreen> createState() => _RiwayatDetailScreenState();
}

class _RiwayatDetailScreenState extends State<RiwayatDetailScreen> {
  bool _menghapus = false;

  Future<void> _hapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus riwayat ini?'),
        content: const Text('Riwayat yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Hapus',
              style: TextStyle(color: AppColors.danger),
            ),
          ),
        ],
      ),
    );
    if (yakin != true) return;

    setState(() => _menghapus = true);
    try {
      await ApiService.hapusRiwayat(widget.riwayat.id);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      showSnack(context, e.toString(), error: true);
      setState(() => _menghapus = false);
    }
  }

  Widget _infoBaris(IconData ikon, String teks) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(
        children: [
          Icon(ikon, size: 15, color: AppColors.textMuted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuHasil(HasilRiwayat h) {
    final k = h.kerusakan;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (h.label != null) ...[
            Pil(
              teks: 'Kemungkinan ${h.label} · skor ${h.skor.toStringAsFixed(1)}',
              warna: warnaLabel(h.label),
              latar: warnaLabelSoft(h.label),
            ),
            const SizedBox(height: 12),
          ],
          Text(
            k.namaKerusakan,
            style: TextStyle(
              fontSize: 18,
              height: 1.2,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Gejala cocok ${h.kecocokan.toStringAsFixed(0)}%',
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
          const SizedBox(height: 8),
          Text(
            k.penjelasan,
            style: TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.riwayat;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail riwayat')),
      body: LebarMaks(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.border),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.namaKategori,
                    style: TextStyle(
                      fontSize: 20,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.3,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _infoBaris(
                    Icons.calendar_today_outlined,
                    _formatTanggal.format(r.tanggal),
                  ),
                  if (r.frekuensi != null && r.frekuensi!.isNotEmpty)
                    _infoBaris(Icons.speed_outlined, 'Frekuensi: ${r.frekuensi}'),
                  if (AuthService.isAdmin)
                    _infoBaris(Icons.person_outline_rounded, 'Oleh ${r.namaUser}'),
                ],
              ),
            ),
            if (r.terdeteksi) ...[
              const JudulBagian('Kemungkinan penyebab',
                  icon: Icons.search_rounded),
              for (var i = 0; i < r.hasil.length; i++) ...[
                if (i > 0) const SizedBox(height: 12),
                _kartuHasil(r.hasil[i]),
              ],
              const JudulBagian('Solusi perbaikan', icon: Icons.build_outlined),
              for (var i = 0; i < r.hasil.length; i++) ...[
                if (i > 0) const SizedBox(height: 16),
                if (r.hasil.length > 1)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      r.hasil[i].kerusakan.namaKerusakan,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                LangkahSolusi(langkah: r.hasil[i].kerusakan.langkahSolusi),
              ],
            ] else ...[
              const JudulBagian('Hasil', icon: Icons.help_outline_rounded),
              AppCard(
                child: Text(
                  'Diagnosa ini belum bisa disimpulkan.',
                  style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
                ),
              ),
            ],
            const JudulBagian('Gejala yang dipilih',
                icon: Icons.checklist_rounded),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: r.gejala
                  .map(
                    (g) => Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: AppColors.chip,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.check_rounded,
                              size: 15, color: AppColors.primary),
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
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: OutlinedButton.icon(
                onPressed: _menghapus ? null : _hapus,
                icon: const Icon(Icons.delete_outline_rounded),
                label: const Text('Hapus riwayat'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.danger,
                  side: BorderSide(color: AppColors.danger.withAlpha(90)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}