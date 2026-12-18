import 'package:flutter/material.dart';

import '../../models/kategori.dart';
import '../../models/kerusakan.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_theme.dart';

class KelolaKerusakanScreen extends StatefulWidget {
  const KelolaKerusakanScreen({super.key});

  @override
  State<KelolaKerusakanScreen> createState() => _KelolaKerusakanScreenState();
}

class _KelolaKerusakanScreenState extends State<KelolaKerusakanScreen> {
  static const _pilihanDampak = ['ringan', 'sedang', 'berat'];

  List<Kategori> _kategori = [];
  List<Kerusakan> _data = [];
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
      final data = await ApiService.getKerusakan(kategoriId: _filter?.id);
      if (!mounted) return;
      setState(() {
        _kategori = kategori;
        _data = data;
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

  Widget _warnaDampak(String d) {
    switch (d) {
      case 'berat':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.dangerSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Berat',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.danger,
            ),
          ),
        );
      case 'ringan':
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.successSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Ringan',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.success,
            ),
          ),
        );
      default:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.warningSoft,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            'Sedang',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.warning,
            ),
          ),
        );
    }
  }

  Future<void> _form({Kerusakan? lama}) async {
    final namaC = TextEditingController(text: lama?.namaKerusakan ?? '');
    final penjelasanC = TextEditingController(text: lama?.penjelasan ?? '');
    final solusiC =
        TextEditingController(text: (lama?.langkahSolusi ?? []).join('\n'));
    Kategori? pilihKategori = lama != null
        ? _kategori.where((k) => k.id == lama.kategoriId).firstOrNull
        : (_filter ?? (_kategori.isNotEmpty ? _kategori.first : null));
    String dampak = lama?.dampak ?? 'sedang';

    final simpan = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text(lama == null ? 'Tambah kerusakan' : 'Ubah kerusakan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppTextField(controller: namaC, label: 'Nama kerusakan'),
                const SizedBox(height: 12),
                AppTextField(
                  controller: penjelasanC,
                  label: 'Penjelasan',
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  controller: solusiC,
                  label: 'Langkah solusi (satu per baris)',
                  maxLines: 4,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<Kategori>(
                  initialValue: pilihKategori,
                  decoration: const InputDecoration(
                    labelText: 'Kategori',
                    border: OutlineInputBorder(),
                  ),
                  items: _kategori
                      .map((k) => DropdownMenuItem(
                            value: k,
                            child: Text(k.namaKategori),
                          ))
                      .toList(),
                  onChanged: (v) => setLocal(() => pilihKategori = v),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: dampak,
                  decoration: const InputDecoration(
                    labelText: 'Dampak ke sistem',
                    border: OutlineInputBorder(),
                  ),
                  items: _pilihanDampak
                      .map((d) => DropdownMenuItem(
                            value: d,
                            child: Text(d[0].toUpperCase() + d.substring(1)),
                          ))
                      .toList(),
                  onChanged: (v) => setLocal(() => dampak = v ?? 'sedang'),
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
    if (namaC.text.trim().isEmpty || pilihKategori == null) {
      if (mounted) showSnack(context, 'Nama dan kategori wajib diisi', error: true);
      return;
    }

    final data = Kerusakan(
      id: lama?.id ?? 0,
      kode: lama?.kode ?? '',
      namaKerusakan: namaC.text.trim(),
      penjelasan: penjelasanC.text.trim(),
      langkahSolusi: solusiC.text
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      kategoriId: pilihKategori!.id,
      dampak: dampak,
    );

    try {
      if (lama == null) {
        await ApiService.tambahKerusakan(data);
      } else {
        await ApiService.ubahKerusakan(data);
      }
      if (!mounted) return;
      showSnack(context, lama == null ? 'Kerusakan ditambahkan' : 'Kerusakan diubah');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _hapus(Kerusakan k) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus kerusakan?'),
        content: Text('"${k.namaKerusakan}" akan dihapus permanen.'),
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
      await ApiService.hapusKerusakan(k.id);
      if (!mounted) return;
      showSnack(context, 'Kerusakan dihapus');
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
    if (_data.isEmpty) {
      return Center(
        child: Text(
          'Belum ada kerusakan.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      itemCount: _data.length,
      itemBuilder: (_, i) {
        final k = _data[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        k.namaKerusakan,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    _warnaDampak(k.dampak),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  k.penjelasan,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondary,
                  ),
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () => _form(lama: k),
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Ubah'),
                    ),
                    TextButton.icon(
                      onPressed: () => _hapus(k),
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
      appBar: AppBar(title: const Text('Kelola kerusakan')),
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