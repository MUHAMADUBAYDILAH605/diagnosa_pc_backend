import 'package:flutter/material.dart';

import '../../models/gejala.dart';
import '../../models/kategori.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_theme.dart';

class KelolaGejalaScreen extends StatefulWidget {
  const KelolaGejalaScreen({super.key});

  @override
  State<KelolaGejalaScreen> createState() => _KelolaGejalaScreenState();
}

class _KelolaGejalaScreenState extends State<KelolaGejalaScreen> {
  List<Kategori> _kategori = [];
  List<Gejala> _gejala = [];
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
      final gejala = await ApiService.getGejala(kategoriId: _filter?.id);
      if (!mounted) return;
      setState(() {
        _kategori = kategori;
        _gejala = gejala;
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

  Future<void> _tambah() async {
    final namaC = TextEditingController();
    Kategori? pilih = _filter ?? (_kategori.isNotEmpty ? _kategori.first : null);

    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Tambah gejala'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                controller: namaC,
                label: 'Nama gejala',
                hint: 'Contoh: Layar berkedip',
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<Kategori>(
                initialValue: pilih,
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
                onChanged: (v) => setLocal(() => pilih = v),
              ),
            ],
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

    if (hasil != true) return;
    if (namaC.text.trim().isEmpty || pilih == null) {
      if (mounted) showSnack(context, 'Nama dan kategori wajib diisi', error: true);
      return;
    }
    try {
      await ApiService.tambahGejala(
        namaGejala: namaC.text.trim(),
        kategoriId: pilih!.id,
      );
      if (!mounted) return;
      showSnack(context, 'Gejala ditambahkan');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _ubah(Gejala g) async {
    final namaC = TextEditingController(text: g.namaGejala);
    Kategori? pilih =
        _kategori.where((k) => k.id == g.kategoriId).firstOrNull;

    final hasil = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Ubah gejala'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(controller: namaC, label: 'Nama gejala'),
              const SizedBox(height: 12),
              DropdownButtonFormField<Kategori>(
                initialValue: pilih,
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
                onChanged: (v) => setLocal(() => pilih = v),
              ),
            ],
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

    if (hasil != true) return;
    if (namaC.text.trim().isEmpty || pilih == null) {
      if (mounted) showSnack(context, 'Nama dan kategori wajib diisi', error: true);
      return;
    }
    try {
      await ApiService.ubahGejala(
        Gejala(
          id: g.id,
          kode: g.kode,
          namaGejala: namaC.text.trim(),
          kategoriId: pilih!.id,
        ),
      );
      if (!mounted) return;
      showSnack(context, 'Gejala diubah');
      _muat();
    } catch (e) {
      if (mounted) showSnack(context, e.toString(), error: true);
    }
  }

  Future<void> _hapus(Gejala g) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus gejala?'),
        content: Text('Gejala "${g.namaGejala}" akan dihapus permanen.'),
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
      await ApiService.hapusGejala(g.id);
      if (!mounted) return;
      showSnack(context, 'Gejala dihapus');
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
    if (_gejala.isEmpty) {
      return Center(
        child: Text(
          'Belum ada gejala.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
      itemCount: _gejala.length,
      itemBuilder: (_, i) {
        final g = _gejala[i];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: AppCard(
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        g.kode,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        g.namaGejala,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Ubah',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _ubah(g),
                ),
                IconButton(
                  tooltip: 'Hapus',
                  icon: Icon(Icons.delete_outline,
                      color: AppColors.danger),
                  onPressed: () => _hapus(g),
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
      appBar: AppBar(title: const Text('Kelola gejala')),
      floatingActionButton: FloatingActionButton(
        onPressed: _tambah,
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