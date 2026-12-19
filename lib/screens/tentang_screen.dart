import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Halaman Tentang LoFo: identitas aplikasi, daftar fitur,
/// pembuat, dan kredit paket yang dipakai.
class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final paddingAtas = MediaQuery.of(context).padding.top;

    return ListView(
      padding: EdgeInsets.fromLTRB(20, paddingAtas + 28, 20, 140),
      children: [
        Center(
          child: Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              gradient: AppTheme.gradienBrand,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.warnaPrimer.withValues(alpha: 0.3),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: const Icon(
              Icons.search_rounded,
              size: 46,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(height: 18),
        const Text(
          'LoFo',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w800,
            color: AppTheme.warnaTeks,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Lost and Found Kampus',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: AppTheme.warnaSekunder,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Hilang? Tenang, ketemu lagi.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13.5,
            color: AppTheme.warnaTeksRedup,
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: AppTheme.warnaPrimer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Versi 1.0.0',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.warnaPrimer,
              ),
            ),
          ),
        ),
        const SizedBox(height: 26),
        _kartuTeks(
          judul: 'Tentang Aplikasi',
          isi:
              'LoFo adalah aplikasi Lost and Found untuk lingkungan '
              'kampus. Mahasiswa yang kehilangan barang atau menemukan '
              'barang orang lain dapat membuat laporan terstruktur '
              'berisi nama barang, kategori, lokasi, ciri-ciri, dan '
              'kontak pelapor. Setiap laporan bergerak melalui status '
              'Hilang, Ditemukan, hingga Sudah Kembali, sehingga '
              'barang yang hilang tidak lagi tenggelam di grup chat.',
        ),
        const SizedBox(height: 16),
        _kartuFitur(),
        const SizedBox(height: 16),
        _kartuTeks(
          judul: 'Dibuat Oleh',
          isi: 'Aditiya - 701240094\n'
              'Kelas 5 D\n'
              'Program Studi Sistem Informasi\n'
              'UIN Sulthan Thaha Saifuddin, Jambi',
        ),
        const SizedBox(height: 16),
        _kartuTeks(
          judul: 'Kredit',
          isi:
              'Dibangun dengan Flutter dan Dart. Paket yang dipakai: '
              'provider (state management), sqflite (database SQLite), '
              'path (jalur file), dan google_fonts (font Plus Jakarta '
              'Sans). Ikon aplikasi dibuat khusus untuk LoFo.',
        ),
      ],
    );
  }

  /// Kartu berisi judul dan paragraf teks.
  Widget _kartuTeks({required String judul, required String isi}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            judul,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isi,
            style: const TextStyle(
              fontSize: 13.5,
              height: 1.6,
              color: AppTheme.warnaTeks,
            ),
          ),
        ],
      ),
    );
  }

  /// Kartu daftar fitur utama aplikasi.
  Widget _kartuFitur() {
    const fitur = <(IconData, String, String)>[
      (
        Icons.post_add_rounded,
        'Lapor Barang',
        'Laporan kehilangan atau temuan dengan form tervalidasi.',
      ),
      (
        Icons.swap_horiz_rounded,
        'Alur Status Jelas',
        'Hilang → Ditemukan → Sudah Kembali, terpantau di timeline.',
      ),
      (
        Icons.search_rounded,
        'Pencarian & Filter',
        'Cari berdasarkan nama, ciri, lokasi, status, dan kategori.',
      ),
      (
        Icons.bar_chart_rounded,
        'Statistik',
        'Persentase barang kembali dan grafik laporan per kategori.',
      ),
      (
        Icons.phone_rounded,
        'Kontak Pelapor',
        'Nomor WhatsApp pelapor siap disalin untuk dihubungi.',
      ),
      (
        Icons.storage_rounded,
        'Tersimpan Permanen',
        'Data tersimpan di database SQLite di dalam HP.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Fitur Utama',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < fitur.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppTheme.warnaPrimer.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    fitur[i].$1,
                    size: 21,
                    color: AppTheme.warnaPrimer,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        fitur[i].$2,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.warnaTeks,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fitur[i].$3,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.45,
                          color: AppTheme.warnaTeksRedup,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
