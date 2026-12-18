import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laporan_barang.dart';
import '../providers/laporan_provider.dart';
import '../theme/app_theme.dart';
import '../utils/transisi.dart';
import '../widgets/kartu_laporan.dart';
import '../widgets/keadaan_kosong.dart';
import 'detail_laporan_screen.dart';

/// Halaman Beranda LoFo.
///
/// Berisi header gradien brand dengan ringkasan statistik, kolom
/// pencarian, filter status dan kategori, lalu daftar laporan.
/// Keadaan memuat (loading), kosong (empty), dan galat (error)
/// semuanya ditangani dengan tampilan khusus.
class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  late final TextEditingController _kontrolerCari;

  @override
  void initState() {
    super.initState();
    // Isi awal kolom pencarian mengikuti kata kunci yang tersimpan
    // di provider, supaya konsisten saat kembali dari tab lain.
    _kontrolerCari = TextEditingController(
      text: context.read<LaporanProvider>().kataKunci,
    );
  }

  @override
  void dispose() {
    _kontrolerCari.dispose();
    super.dispose();
  }

  void _bukaDetail(LaporanBarang laporan) {
    Navigator.of(context).push(
      ruteGeserKanan(DetailLaporanScreen(laporan: laporan)),
    );
  }

  void _resetFilter() {
    _kontrolerCari.clear();
    context.read<LaporanProvider>().resetFilter();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<LaporanProvider>(
      builder: (context, provider, child) {
        return RefreshIndicator(
          color: AppTheme.warnaPrimer,
          onRefresh: provider.segarkan,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            children: [
              _header(context, provider),
              _kolomPencarian(provider),
              const SizedBox(height: 16),
              _filterStatus(provider),
              const SizedBox(height: 10),
              _filterKategori(provider),
              const SizedBox(height: 22),
              _judulDaftar(provider),
              const SizedBox(height: 12),
              _isiDaftar(provider),
              // Ruang bawah agar kartu terakhir tidak tertutup
              // navigasi pill dan tombol Lapor Barang.
              const SizedBox(height: 140),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Header gradien brand + ringkasan statistik
  // ---------------------------------------------------------------------------

  Widget _header(BuildContext context, LaporanProvider provider) {
    final paddingAtas = MediaQuery.of(context).padding.top;

    return Container(
      padding: EdgeInsets.fromLTRB(20, paddingAtas + 18, 20, 24),
      decoration: const BoxDecoration(
        gradient: AppTheme.gradienBrand,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.search_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'LoFo',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    'Lost and Found Kampus',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Barang hilang di kampus?',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hilang? Tenang, ketemu lagi. Lapor dan temukan barang '
            'di sini, tanpa tenggelam di grup chat.',
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _statistikMini('Total Laporan', provider.totalLaporan),
              const SizedBox(width: 10),
              _statistikMini('Masih Hilang', provider.jumlahHilang),
              const SizedBox(width: 10),
              _statistikMini('Sudah Kembali', provider.jumlahKembali),
            ],
          ),
        ],
      ),
    );
  }

  /// Kartu statistik kecil transparan di dalam header.
  Widget _statistikMini(String label, int nilai) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$nilai',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                height: 1.1,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Colors.white.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Pencarian dan filter
  // ---------------------------------------------------------------------------

  Widget _kolomPencarian(LaporanProvider provider) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.warnaBorder),
          boxShadow: [
            BoxShadow(
              color: AppTheme.warnaPrimer.withValues(alpha: 0.05),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: TextField(
          controller: _kontrolerCari,
          onChanged: provider.aturKataKunci,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Cari nama barang, ciri, atau lokasi...',
            prefixIcon: const Icon(
              Icons.search_rounded,
              color: AppTheme.warnaTeksRedup,
            ),
            suffixIcon: _kontrolerCari.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppTheme.warnaTeksRedup,
                    ),
                    onPressed: () {
                      _kontrolerCari.clear();
                      provider.aturKataKunci('');
                    },
                  ),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
          ),
        ),
      ),
    );
  }

  /// Baris chip filter status: Semua, Hilang, Ditemukan, Sudah Kembali.
  Widget _filterStatus(LaporanProvider provider) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _ChipFilter(
            label: 'Semua',
            terpilih: provider.filterStatus == null,
            warnaAktif: AppTheme.warnaPrimer,
            onTap: () => provider.aturFilterStatus(null),
          ),
          for (final status in StatusBarang.values) ...[
            const SizedBox(width: 8),
            _ChipFilter(
              label: status.label,
              terpilih: provider.filterStatus == status,
              warnaAktif: status.warna,
              warnaTitik: status.warna,
              onTap: () => provider.aturFilterStatus(status),
            ),
          ],
        ],
      ),
    );
  }

  /// Baris chip filter kategori dengan ikon tiap kategori.
  Widget _filterKategori(LaporanProvider provider) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          _ChipFilter(
            label: 'Semua Kategori',
            terpilih: provider.filterKategori == null,
            warnaAktif: AppTheme.warnaPrimer,
            onTap: () => provider.aturFilterKategori(null),
          ),
          for (final kategori in KategoriBarang.values) ...[
            const SizedBox(width: 8),
            _ChipFilter(
              label: kategori.labelSingkat,
              ikon: kategori.ikon,
              terpilih: provider.filterKategori == kategori,
              warnaAktif: kategori.warna,
              onTap: () => provider.aturFilterKategori(kategori),
            ),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Daftar laporan dan keadaannya
  // ---------------------------------------------------------------------------

  Widget _judulDaftar(LaporanProvider provider) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          const Expanded(
            child: Text(
              'Laporan Terbaru',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppTheme.warnaTeks,
              ),
            ),
          ),
          Text(
            '${provider.daftarTampil.length} laporan',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppTheme.warnaTeksRedup,
            ),
          ),
        ],
      ),
    );
  }

  /// Isi daftar sesuai keadaan: loading, error, kosong, atau daftar kartu.
  Widget _isiDaftar(LaporanProvider provider) {
    // Keadaan memuat: hanya saat data belum pernah termuat,
    // supaya refresh tidak mengosongkan layar.
    if (provider.sedangMemuat && !provider.adaData) {
      return const Padding(
        padding: EdgeInsets.only(top: 64),
        child: Column(
          children: [
            CircularProgressIndicator(color: AppTheme.warnaPrimer),
            SizedBox(height: 16),
            Text(
              'Memuat laporan...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppTheme.warnaTeksRedup,
              ),
            ),
          ],
        ),
      );
    }

    // Keadaan galat.
    if (provider.pesanError != null && !provider.adaData) {
      return KeadaanKosong(
        ikon: Icons.cloud_off_rounded,
        judul: 'Ada yang bermasalah',
        pesan: provider.pesanError!,
        teksTombol: 'Coba Lagi',
        onTombol: provider.muatData,
      );
    }

    // Keadaan kosong: belum ada laporan sama sekali.
    if (!provider.adaData) {
      return const KeadaanKosong(
        ikon: Icons.search_rounded,
        judul: 'Belum ada laporan',
        pesan:
            'Kehilangan barang atau menemukan barang orang lain? '
            'Tekan tombol Lapor Barang untuk laporan pertamamu.',
      );
    }

    // Keadaan kosong hasil pencarian/filter.
    final daftar = provider.daftarTampil;
    if (daftar.isEmpty) {
      return KeadaanKosong(
        ikon: Icons.search_off_rounded,
        judul: 'Tidak ditemukan',
        pesan:
            'Tidak ada laporan yang cocok dengan pencarian atau '
            'filter saat ini. Coba kata kunci lain ya.',
        teksTombol: 'Reset Filter',
        onTombol: _resetFilter,
      );
    }

    // Daftar kartu dengan animasi muncul bergantian (staggered).
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          for (int i = 0; i < daftar.length; i++) ...[
            if (i > 0) const SizedBox(height: 12),
            _kartuBeranimasi(i, daftar[i]),
          ],
        ],
      ),
    );
  }

  /// Kartu yang muncul dengan fade + geser naik, bergantian per urutan.
  /// Jeda dibatasi untuk 9 item pertama agar daftar panjang tidak lambat.
  Widget _kartuBeranimasi(int indeks, LaporanBarang laporan) {
    final mulai = indeks.clamp(0, 8) * 0.06;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 700),
      curve: Interval(mulai, 1, curve: Curves.easeOutCubic),
      builder: (context, nilai, child) {
        return Opacity(
          opacity: nilai,
          child: Transform.translate(
            offset: Offset(0, 24 * (1 - nilai)),
            child: child,
          ),
        );
      },
      child: KartuLaporan(
        laporan: laporan,
        onTap: () => _bukaDetail(laporan),
      ),
    );
  }
}

/// Chip filter custom dengan perubahan warna halus saat dipilih.
class _ChipFilter extends StatelessWidget {
  final String label;
  final bool terpilih;
  final Color warnaAktif;
  final Color? warnaTitik;
  final IconData? ikon;
  final VoidCallback onTap;

  const _ChipFilter({
    required this.label,
    required this.terpilih,
    required this.warnaAktif,
    required this.onTap,
    this.warnaTitik,
    this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    final warnaTeks = terpilih ? Colors.white : AppTheme.warnaTeks;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: terpilih ? warnaAktif : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: terpilih ? warnaAktif : AppTheme.warnaBorder,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (warnaTitik != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: terpilih ? Colors.white : warnaTitik,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
            ],
            if (ikon != null) ...[
              Icon(ikon, size: 16, color: warnaTeks),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: warnaTeks,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
