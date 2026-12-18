import 'package:flutter/material.dart';

import '../../models/fuzzy_variabel.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_theme.dart';

class KelolaHimpunanScreen extends StatefulWidget {
  const KelolaHimpunanScreen({super.key});

  @override
  State<KelolaHimpunanScreen> createState() => _KelolaHimpunanScreenState();
}

class _KelolaHimpunanScreenState extends State<KelolaHimpunanScreen> {
  List<FuzzyVariabel> _variabel = [];
  bool _loading = true;
  String? _error;
  bool _menyimpan = false;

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
      final data = await ApiService.getFuzzyVariabel();
      if (!mounted) return;
      setState(() => _variabel = data);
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

  Future<void> _ubah(FuzzyHimpunan h) async {
    final aC = TextEditingController(text: h.a.toString());
    final bC = TextEditingController(text: h.b.toString());
    final cC = TextEditingController(text: h.c.toString());
    final dC = TextEditingController(text: h.d.toString());

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Ubah "${h.nama}"'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: aC,
                label: 'a (batas bawah)',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: bC,
                label: 'b',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: cC,
                label: 'c',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 10),
              AppTextField(
                controller: dC,
                label: 'd (batas atas)',
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (simpan != true) return;

    final a = double.tryParse(aC.text);
    final b = double.tryParse(bC.text);
    final c = double.tryParse(cC.text);
    final d = double.tryParse(dC.text);
    if (a == null || b == null || c == null || d == null) {
      if (mounted) showSnack(context, 'Isi angka yang valid', error: true);
      return;
    }
    if (!(a <= b && b <= c && c <= d)) {
      if (mounted) {
        showSnack(context, 'Urutan harus a ≤ b ≤ c ≤ d', error: true);
      }
      return;
    }

    final baru = FuzzyHimpunan(
      id: h.id,
      variabelId: h.variabelId,
      nama: h.nama,
      urutan: h.urutan,
      a: a,
      b: b,
      c: c,
      d: d,
    );

    setState(() => _menyimpan = true);
    try {
      await ApiService.ubahHimpunan([baru]);
      if (!mounted) return;
      showSnack(context, 'Himpunan diperbarui');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Widget _kartuVariabel(FuzzyVariabel v) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    v.nama,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: v.isOutput
                        ? AppColors.dangerSoft
                        : AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    v.isOutput ? 'Output' : 'Input',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: v.isOutput
                          ? AppColors.danger
                          : AppColors.primaryDark,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              'Rentang ${v.batasMin.toStringAsFixed(0)}–${v.batasMaks.toStringAsFixed(0)}'
              '${v.satuan.isNotEmpty ? ' ${v.satuan}' : ''}',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 10),
            for (final h in v.himpunan)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: _menyimpan ? null : () => _ubah(h),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            h.nama,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text,
                            ),
                          ),
                        ),
                        Text(
                          '[${h.a.toStringAsFixed(0)}, '
                          '${h.b.toStringAsFixed(0)}, '
                          '${h.c.toStringAsFixed(0)}, '
                          '${h.d.toStringAsFixed(0)}]',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.edit_outlined,
                            size: 16, color: AppColors.textMuted),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola himpunan fuzzy')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _muat,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      AppCard(
                        color: AppColors.primarySoft,
                        child: Text(
                          'Ketuk satu himpunan untuk mengubah titik a, b, c, d. '
                          'Pastikan a ≤ b ≤ c ≤ d. Perubahan langsung dipakai '
                          'oleh perhitungan Mamdani.',
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final v in _variabel) _kartuVariabel(v),
                    ],
                  ),
                ),
    );
  }
}