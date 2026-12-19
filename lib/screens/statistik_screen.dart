import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laporan_barang.dart';
import '../providers/laporan_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/keadaan_kosong.dart';

/// Halaman Statistik LoFo.
///
/// Menampilkan persentase barang yang berhasil kembali sebagai
/// angka utama, ringkasan jumlah per status, grafik batang laporan
/// per kategori (dibuat manual tanpa library chart, lebar batangnya
/// beranimasi), dan kartu insight lokasi/kategori terbanyak.
class StatistikScreen extends StatelessWidget {
  const StatistikScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paddingAtas = MediaQuery.of(context).padding.top;

    return Consumer<LaporanProvider>(
      builder: (context, provider, child) {
        return ListView(
          padding: EdgeInsets.fromLTRB(20, paddingAtas + 20, 20, 140),
          children: [
            const Text(
              'Statistik',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppTheme.warnaTeks,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Seberapa efektif barang hilang kembali ke pemiliknya.',
              style: TextStyle(
                fontSize: 13.5,
                color: AppTheme.warnaTeksRedup,
              ),
            ),
            const SizedBox(height: 22),
            if (provider.sedangMemuat && !provider.adaData)
              const Padding(
                padding: EdgeInsets.only(top: 64),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.warnaPrimer,
                  ),
                ),
              )
            else if (!provider.adaData)
              const KeadaanKosong(
                ikon: Icons.bar_chart_rounded,
                judul: 'Belum ada data',
                pesan:
                    'Statistik akan muncul setelah ada laporan barang '
                    'yang masuk.',
              )
            else ...[
              _kartuPersentase(provider),
              const SizedBox(height: 16),
              _gridRingkasan(provider),
              const SizedBox(height: 16),
              _grafikKategori(provider),
              const SizedBox(height: 16),
              _kartuInsight(provider),
            ],
          ],
        );
      },
    );
  }

  /// Kartu utama gradien: persentase barang kembali + progress bar.
  Widget _kartuPersentase(LaporanProvider provider) {
    final persen = provider.persentaseKembali;

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppTheme.gradienBrand,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.warnaPrimer.withValues(alpha: 0.25),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Angka persen ikut beranimasi naik dari 0.
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: persen),
                duration: const Duration(milliseconds: 900),
                curve: Curves.easeOutCubic,
                builder: (context, nilai, child) {
                  return Text(
                    '${nilai.round()}%',
                    style: const TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      height: 1,
                    ),
                  );
                },
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    'barang berhasil kembali\nke pemiliknya',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.4,
                      fontWeight: FontWeight.w600,
                      color: Colors.white.withValues(alpha: 0.92),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: persen / 100),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, nilai, child) {
              return ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: nilai.clamp(0.0, 1.0).toDouble(),
                  minHeight: 10,
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  valueColor: const AlwaysStoppedAnimation(Colors.white),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          Text(
            '${provider.jumlahKembali} dari ${provider.totalLaporan} '
            'laporan sudah tuntas.',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.white.withValues(alpha: 0.88),
            ),
          ),
        ],
      ),
    );
  }

  /// Grid 2x2 kartu ringkasan jumlah laporan.
  Widget _gridRingkasan(LaporanProvider provider) {
    final kartu = <Widget>[
      _kartuRingkasan(
        ikon: Icons.inventory_2_rounded,
        warna: AppTheme.warnaPrimer,
        nilai: provider.totalLaporan,
        label: 'Total Laporan',
      ),
      _kartuRingkasan(
        ikon: StatusBarang.hilang.ikon,
        warna: StatusBarang.hilang.warna,
        nilai: provider.jumlahHilang,
        label: 'Masih Hilang',
      ),
      _kartuRingkasan(
        ikon: StatusBarang.ditemukan.ikon,
        warna: StatusBarang.ditemukan.warna,
        nilai: provider.jumlahDitemukan,
        label: 'Ditemukan',
      ),
      _kartuRingkasan(
        ikon: StatusBarang.kembali.ikon,
        warna: StatusBarang.kembali.warna,
        nilai: provider.jumlahKembali,
        label: 'Sudah Kembali',
      ),
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: kartu.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
        mainAxisExtent: 142,
      ),
      itemBuilder: (context, indeks) => kartu[indeks],
    );
  }

  Widget _kartuRingkasan({
    required IconData ikon,
    required Color warna,
    required int nilai,
    required String label,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, size: 21, color: warna),
          ),
          const SizedBox(height: 12),
          Text(
            '$nilai',
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.warnaTeksRedup,
            ),
          ),
        ],
      ),
    );
  }

  /// Grafik batang horizontal jumlah laporan per kategori.
  Widget _grafikKategori(LaporanProvider provider) {
    final perKategori = provider.jumlahPerKategori;
    final nilaiMaks = perKategori.values.fold(0, (a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Laporan per Kategori',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
          const SizedBox(height: 18),
          for (final kategori in KategoriBarang.values) ...[
            _barisGrafik(
              kategori: kategori,
              jumlah: perKategori[kategori] ?? 0,
              nilaiMaks: nilaiMaks,
            ),
            if (kategori != KategoriBarang.values.last)
              const SizedBox(height: 14),
          ],
        ],
      ),
    );
  }

  /// Satu baris grafik: ikon + label, batang beranimasi, angka.
  Widget _barisGrafik({
    required KategoriBarang kategori,
    required int jumlah,
    required int nilaiMaks,
  }) {
    final proporsi = nilaiMaks == 0 ? 0.0 : jumlah / nilaiMaks;

    return Row(
      children: [
        SizedBox(
          width: 112,
          child: Row(
            children: [
              Icon(kategori.ikon, size: 18, color: kategori.warna),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  kategori.labelSingkat,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.warnaTeks,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFFEDF2F0),
              borderRadius: BorderRadius.circular(999),
            ),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: proporsi),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeOutCubic,
              builder: (context, nilai, child) {
                return FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: nilai.clamp(0.0, 1.0).toDouble(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: kategori.warna,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 24,
          child: Text(
            '$jumlah',
            textAlign: TextAlign.right,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
        ),
      ],
    );
  }

  /// Kartu insight: lokasi dan kategori dengan laporan terbanyak.
  Widget _kartuInsight(LaporanProvider provider) {
    final lokasi = provider.lokasiTerbanyak;
    final kategori = provider.kategoriTerbanyak;
    if (lokasi == null || kategori == null) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.warnaAksen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.warnaAksen.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.warnaAksen.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_rounded,
              size: 23,
              color: Color(0xFFB45309),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Tahukah kamu?',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.warnaTeks,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Lokasi dengan laporan terbanyak adalah ${lokasi.key} '
                  '(${lokasi.value} laporan), dan barang yang paling '
                  'sering dilaporkan adalah kategori '
                  '${kategori.key.label} (${kategori.value} laporan). '
                  'Lebih waspada di sana ya!',
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.55,
                    color: AppTheme.warnaTeks,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
