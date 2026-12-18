import 'package:flutter/material.dart';

import '../models/laporan_barang.dart';
import '../theme/app_theme.dart';
import '../utils/format_tanggal.dart';
import 'badge_status.dart';

/// Kartu satu laporan barang di daftar beranda.
///
/// Susunannya dirancang agar informasi terpenting terbaca dalam
/// sekali lirik: ikon kategori berwarna di kiri, nama barang dan
/// badge status di baris pertama, lokasi + waktu di baris kedua,
/// lalu cuplikan ciri-ciri barang.
///
/// Ikon kategori dibungkus [Hero] supaya saat kartu ditekan, ikon
/// "terbang" membesar menuju header halaman detail.
class KartuLaporan extends StatelessWidget {
  final LaporanBarang laporan;
  final VoidCallback onTap;

  const KartuLaporan({
    super.key,
    required this.laporan,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final kategori = laporan.kategori;

    return Container(
      decoration: AppTheme.dekorasiKartu(),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Hero(
                  tag: 'ikon-laporan-${laporan.id ?? laporan.namaBarang}',
                  child: Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: kategori.warna.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      kategori.ikon,
                      size: 27,
                      color: kategori.warna,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              laporan.namaBarang,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppTheme.warnaTeks,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          BadgeStatus(status: laporan.status),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 14,
                            color: AppTheme.warnaTeksRedup,
                          ),
                          const SizedBox(width: 3),
                          Flexible(
                            child: Text(
                              laporan.lokasi,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.warnaTeksRedup,
                              ),
                            ),
                          ),
                          const Text(
                            '  •  ',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.warnaTeksRedup,
                            ),
                          ),
                          Text(
                            labelTanggalRelatif(laporan.tanggal),
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppTheme.warnaTeksRedup,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        laporan.deskripsi,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          height: 1.45,
                          color: AppTheme.warnaTeksRedup,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
