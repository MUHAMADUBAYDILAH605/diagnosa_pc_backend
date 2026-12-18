import 'package:flutter/material.dart';

import '../../models/aturan.dart';
import '../../models/gejala.dart';
import '../../models/kategori.dart';
import '../../models/kerusakan.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_theme.dart';

class KelolaAturanScreen extends StatefulWidget {
  const KelolaAturanScreen({super.key});

  @override
  State<KelolaAturanScreen> createState() => _KelolaAturanScreenState();
}

class _KelolaAturanScreenState extends State<KelolaAturanScreen> {
  List<Kategori> _kategori = [];
  List<Aturan> _aturan = [];
  Kategori? _filter;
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
      final kategori = await ApiService.getKategori();
      final aturan = await ApiService.getAturan(kategoriId: _filter?.id);
      if (!mounted) return;
      setState(() {
        _kategori = kategori;
        _aturan = aturan;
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

  Future<void> _pilihFilter(Kategori? k) async {
    setState(() => _filter = k);
    await _muat();
  }

  Future<void> _form({Aturan? lama}) async {
    final kategoriTarget =
        _filter ?? (_kategori.isNotEmpty ? _kategori.first : null);
    if (kategoriTarget == null) {
      showSnack(context, 'Belum ada kategori', error: true);
      return;
    }

    List<Gejala> gejala;
    List<Kerusakan> kerusakan;
    try {
      (gejala, kerusakan) = await (
        ApiService.getGejala(kategoriId: kategoriTarget.id),
        ApiService.getKerusakan(kategoriId: kategoriTarget.id),
      ).wait;
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
      return;
    }

    if (!mounted) return;

    Kerusakan? pilihKerusakan = lama != null
        ? kerusakan.where((k) => k.id == lama.kerusakanId).firstOrNull
        : (kerusakan.isNotEmpty ? kerusakan.first : null);
    final dipilih = <int>{
      if (lama != null) ...lama.gejalaIds,
    };

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(lama == null ? 'Tambah aturan' : 'Ubah aturan'),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButtonFormField<Kerusakan>(
                    initialValue: pilihKerusakan,
                    decoration: const InputDecoration(
                      labelText: 'THEN kerusakan',
                      border: OutlineInputBorder(),
                    ),
                    items: kerusakan
                        .map((k) => DropdownMenuItem(
                              value: k,
                              child: Text(k.namaKerusakan),
                            ))
                        .toList(),
                    onChanged: (v) => setLocal(() => pilihKerusakan = v),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'IF gejala (pilih satu atau lebih):',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  for (final g in gejala)
                    CheckboxListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      value: dipilih.contains(g.id),
                      title: Text(g.namaGejala),
                      onChanged: (v) => setLocal(() {
                        if (v == true) {
                          dipilih.add(g.id);
                        } else {
                          dipilih.remove(g.id);
                        }
                      }),
                    ),
                ],
              ),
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
    if (pilihKerusakan == null || dipilih.isEmpty) {
      if (mounted) {
        showSnack(context, 'Pilih kerusakan dan minimal satu gejala',
            error: true);
      }
      return;
    }

    try {
      if (lama == null) {
        await ApiService.tambahAturan(
          kerusakanId: pilihKerusakan!.id,
          gejalaIds: dipilih.toList(),
        );
      } else {
        await ApiService.ubahAturan(
          id: lama.id,
          kerusakanId: pilihKerusakan!.id,
          gejalaIds: dipilih.toList(),
        );
      }
      if (!mounted) return;
      showSnack(context, lama == null ? 'Aturan ditambahkan' : 'Aturan diubah');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _hapus(Aturan a) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus aturan?'),
        content: Text('${a.kode}: ${a.namaKerusakan}'),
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
      await ApiService.hapusAturan(a.id);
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
          'Belum ada aturan.',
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
                  'IF ${a.gejala.map((g) => g.kode).join(' AND ')}',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'THEN ${a.namaKerusakan}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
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
      appBar: AppBar(title: const Text('Aturan Forward Chaining')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _form(),
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('Semua'),
                    selected: _filter == null,
                    onSelected: (_) => _pilihFilter(null),
                  ),
                  const SizedBox(width: 8),
                  for (final k in _kategori) ...[
                    ChoiceChip(
                      label: Text(k.namaKategori),
                      selected: _filter?.id == k.id,
                      onSelected: (_) => _pilihFilter(k),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(child: _isi()),
        ],
      ),
    );
  }
}