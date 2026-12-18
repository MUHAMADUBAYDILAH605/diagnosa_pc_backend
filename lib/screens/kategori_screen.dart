import 'package:flutter/material.dart';

import '../models/kategori.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/app_parts.dart';
import '../widgets/app_theme.dart';
import '../widgets/illustrations.dart';
import '../widgets/pc_illustration.dart';
import 'gejala_screen.dart';

class KategoriScreen extends StatefulWidget {
  const KategoriScreen({super.key});

  @override
  State<KategoriScreen> createState() => _KategoriScreenState();
}

class _KategoriScreenState extends State<KategoriScreen> {
  List<Kategori> _data = [];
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
      final data = await ApiService.getKategori();
      if (!mounted) return;
      setState(() => _data = data);
    } catch (e) {
      if (!mounted) return;
      if (e is ApiException && e.sesiHabis) {
        await _kembaliKeLogin();
        return;
      }
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _kembaliKeLogin() async {
    await AuthService.logout();
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
  }

  Widget _header() {
    final nama = (AuthService.pengguna?.nama ?? '').split(' ').first;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Container(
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
                    nama.isEmpty ? 'Halo' : 'Halo, $nama',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Komputermu kenapa?',
                    style: TextStyle(
                      fontSize: 24,
                      height: 1.15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.5,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Pilih jenis masalahnya di bawah.',
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 110, height: 100, child: PcIllustration()),
          ],
        ),
      ),
    );
  }

  Widget _kartu(Kategori k) {
    final hardware = k.isHardware;
    final latar = hardware ? AppColors.primarySoft : AppColors.warningSoft;
    final warna = hardware ? AppColors.primaryDark : AppColors.warning;

    return AppCard(
      padding: const EdgeInsets.all(14),
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => GejalaScreen(kategori: k)),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: latar,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(ikonKategori(k.ikon), color: warna, size: 22),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_rounded,
                size: 18,
                color: AppColors.textMuted,
              ),
            ],
          ),
          const Spacer(),
          Text(
            k.namaKategori,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              height: 1.25,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            k.deskripsi,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: AppColors.textMuted),
          ),
        ],
      ),
    );
  }

  List<Widget> _bagian(String judul, IconData ikon, List<Kategori> data) {
    if (data.isEmpty) return [];
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: JudulBagian(
            judul,
            icon: ikon,
            padding: const EdgeInsets.only(top: 20, bottom: 10),
          ),
        ),
      ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        sliver: SliverGrid(
          delegate: SliverChildBuilderDelegate(
            (context, i) => _kartu(data[i]),
            childCount: data.length,
          ),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 240,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: 142,
          ),
        ),
      ),
    ];
  }

  Widget _tips() {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lightbulb_outline_rounded,
              size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Belum yakin? Pilih yang paling mendekati. Di layar berikutnya kamu bisa centang beberapa gejala sekaligus.',
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hardware = _data.where((k) => k.isHardware).toList();
    final software = _data.where((k) => !k.isHardware).toList();

    return Scaffold(
      body: SafeArea(
        child: LebarMaks(
          child: RefreshIndicator(
            onRefresh: _muat,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _header()),
                if (_loading && _data.isEmpty)
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (_error != null && _data.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: PesanKosong(
                      gambar: const IlustrasiError(),
                      judul: 'Data belum bisa dimuat',
                      pesan: _error ?? 'Terjadi kesalahan',
                      tombol: 'Coba lagi',
                      onTombol: _muat,
                    ),
                  )
                else ...[
                  ..._bagian('Hardware', Icons.memory_rounded, hardware),
                  ..._bagian('Software', Icons.apps_rounded, software),
                  SliverToBoxAdapter(child: _tips()),
                ],
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 0,
        onDestinationSelected: (i) {
          if (i == 1) Navigator.of(context).pushNamed('/riwayat');
          if (i == 2) Navigator.of(context).pushNamed('/profil');
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.computer_outlined),
            selectedIcon: Icon(Icons.computer),
            label: 'Diagnosa',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}