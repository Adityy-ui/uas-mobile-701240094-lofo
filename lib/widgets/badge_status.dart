import 'package:flutter/material.dart';

import '../models/laporan_barang.dart';

/// Label pill kecil penanda status laporan.
///
/// Warna mengikuti status (oranye/emerald/biru) dengan titik indikator
/// di kiri teks, supaya status terbaca sekilas tanpa membaca tulisan.
/// Varian [terang] dipakai di atas header gradien berwarna.
class BadgeStatus extends StatelessWidget {
  final StatusBarang status;

  /// True bila badge ditaruh di atas latar berwarna gelap/gradien.
  final bool terang;

  const BadgeStatus({
    super.key,
    required this.status,
    this.terang = false,
  });

  @override
  Widget build(BuildContext context) {
    final warnaLatar = terang
        ? Colors.white.withValues(alpha: 0.22)
        : status.warna.withValues(alpha: 0.12);
    final warnaTitik = terang ? Colors.white : status.warna;
    final warnaTeks = terang
        ? Colors.white
        : Color.lerp(status.warna, Colors.black, 0.18)!;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: warnaLatar,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: warnaTitik,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status.label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: warnaTeks,
            ),
          ),
        ],
      ),
    );
  }
}
