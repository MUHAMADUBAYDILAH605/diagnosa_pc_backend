import 'package:flutter/material.dart';

import '../../models/fuzzy_aturan.dart';
import '../../models/fuzzy_variabel.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_theme.dart';

class KelolaAturanFuzzyScreen extends StatefulWidget {
  const KelolaAturanFuzzyScreen({super.key});

  @override
  State<KelolaAturanFuzzyScreen> createState() =>
      _KelolaAturanFuzzyScreenState();
}

class _KelolaAturanFuzzyScreenState extends State<KelolaAturanFuzzyScreen> {
  List<FuzzyAturan> _aturan = [];
  List<FuzzyVariabel> _variabel = [];
  bool _loading = true;
  String? _error;

  FuzzyVariabel? get _output => _variabel.where((v) => v.isOutput).firstOrNull;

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
      final (aturan, variabel) = await (
        ApiService.getFuzzyAturan(),
        ApiService.getFuzzyVariabel(),
      ).wait;
      if (!mounted) return;
      setState(() {
        _aturan = aturan;
        _variabel = variabel;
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

  List<FuzzyHimpunan> _himpunanUntuk(String kode) {
    final v = _variabel.where((x) => !x.isOutput && x.kode == kode).firstOrNull;
    return v?.himpunan ?? [];
  }

  Future<void> _form({FuzzyAturan? lama}) async {
    final out = _output;
    if (out == null) {
      showSnack(context, 'Variabel output belum ada', error: true);
      return;
    }

    final himpKecocokan = _himpunanUntuk('kecocokan');
    final himpFrekuensi = _himpunanUntuk('frekuensi');
    final himpDampak = _himpunanUntuk('dampak');

    if (himpKecocokan.isEmpty ||
        himpFrekuensi.isEmpty ||
        himpDampak.isEmpty) {
      showSnack(
        context,
        'Himpunan input kecocokan/frekuensi/dampak belum lengkap',
        error: true,
      );
      return;
    }

    FuzzyHimpunan? pKecocokan;
    FuzzyHimpunan? pFrekuensi;
    FuzzyHimpunan? pDampak;
    FuzzyHimpunan? pHasil;

    if (lama != null) {
      final ids = lama.kondisiIds;
      pKecocokan = himpKecocokan
          .where((h) => ids.isNotEmpty && h.id == ids[0])
          .firstOrNull;
      pFrekuensi = himpFrekuensi
          .where((h) => ids.length > 1 && h.id == ids[1])
          .firstOrNull;
      pDampak = himpDampak
          .where((h) => ids.length > 2 && h.id == ids[2])
          .firstOrNull;
      pHasil =
          out.himpunan.where((h) => h.id == lama.hasilHimpunanId).firstOrNull;
    }

    pKecocokan ??= himpKecocokan.first;
    pFrekuensi ??= himpFrekuensi.first;
    pDampak ??= himpDampak.first;
    pHasil ??= out.himpunan.isNotEmpty ? out.himpunan.first : null;

    if (pHasil == null) {
      showSnack(context, 'Himpunan output belum ada', error: true);
      return;
    }

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(lama == null ? 'Tambah aturan fuzzy' : 'Ubah aturan fuzzy'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _dropdownHimpunan(
                  label: 'IF Kecocokan',
                  items: himpKecocokan,
                  nilai: pKecocokan,
                  onChanged: (v) => setLocal(() => pKecocokan = v),
                ),
                const SizedBox(height: 10),
                _dropdownHimpunan(
                  label: 'AND Frekuensi',
                  items: himpFrekuensi,
                  nilai: pFrekuensi,
                  onChanged: (v) => setLocal(() => pFrekuensi = v),
                ),
                const SizedBox(height: 10),
                _dropdownHimpunan(
                  label: 'AND Dampak',
                  items: himpDampak,
                  nilai: pDampak,
                  onChanged: (v) => setLocal(() => pDampak = v),
                ),
                const SizedBox(height: 10),
                _dropdownHimpunan(
                  label: 'THEN Kemungkinan',
                  items: out.himpunan,
                  nilai: pHasil,
                  onChanged: (v) => setLocal(() => pHasil = v),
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
      ),
    );

    if (simpan != true) return;
    if (pKecocokan == null ||
        pFrekuensi == null ||
        pDampak == null ||
        pHasil == null) {
      if (mounted) showSnack(context, 'Semua bagian harus dipilih', error: true);
      return;
    }

    final kondisiIds = [pKecocokan!.id, pFrekuensi!.id, pDampak!.id];
    try {
      if (lama == null) {
        await ApiService.tambahFuzzyAturan(
          kondisiIds: kondisiIds,
          hasilHimpunanId: pHasil!.id,
        );
      } else {
        await ApiService.ubahFuzzyAturan(
          id: lama.id,
          kondisiIds: kondisiIds,
          hasilHimpunanId: pHasil!.id,
        );
      }
      if (!mounted) return;
      showSnack(context, lama == null ? 'Aturan ditambahkan' : 'Aturan diubah');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Widget _dropdownHimpunan({
    required String label,
    required List<FuzzyHimpunan> items,
    required FuzzyHimpunan? nilai,
    required ValueChanged<FuzzyHimpunan?> onChanged,
  }) {
    return DropdownButtonFormField<FuzzyHimpunan>(
      initialValue: items.contains(nilai) ? nilai : null,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      items: items
          .map((h) => DropdownMenuItem(value: h, child: Text(h.nama)))
          .toList(),
      onChanged: onChanged,
    );
  }

  Future<void> _hapus(FuzzyAturan a) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus aturan fuzzy?'),
        content: Text(a.teks.isEmpty ? a.kode : a.teks),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yakin != true) return;
    try {
      await ApiService.hapusFuzzyAturan(a.id);
      if (!mounted) return;
      showSnack(context, 'Aturan dihapus');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Widget _isi() {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(_error!, textAlign: TextAlign.center),
        ),
      );
    }
    if (_aturan.isEmpty) {
      return Center(
        child: Text(
          'Belum ada aturan fuzzy.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      itemCount: _aturan.length,
      itemBuilder: (_, i) {
        final a = _aturan[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  a.kode,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  a.teks.isEmpty ? 'IF ... THEN ${a.hasil}' : a.teks,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: AppColors.text,
                  ),
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _form(lama: a),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Ubah'),
                    ),
                    TextButton.icon(
                      onPressed: () => _hapus(a),
                      icon: Icon(Icons.delete_outline,
                          size: 18, color: AppColors.danger),
                      label: Text(
                        'Hapus',
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aturan fuzzy Mamdani')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _form(),
        child: const Icon(Icons.add),
      ),
      body: _isi(),
    );
  }
}