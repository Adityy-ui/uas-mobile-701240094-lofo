import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Tampilan keadaan kosong (empty state) LoFo.
///
/// Dipakai saat belum ada laporan, hasil pencarian tidak ditemukan,
/// atau statistik belum punya data. Keadaan kosong yang dirancang
/// dengan baik membuat aplikasi terasa selesai, bukan rusak:
/// ada ikon, penjelasan, dan bila perlu tombol tindakan.
class KeadaanKosong extends StatelessWidget {
  final IconData ikon;
  final String judul;
  final String pesan;

  /// Teks tombol tindakan; kosongkan bila tidak perlu tombol.
  final String? teksTombol;

  /// Aksi saat tombol ditekan.
  final VoidCallback? onTombol;

  const KeadaanKosong({
    super.key,
    required this.ikon,
    required this.judul,
    required this.pesan,
    this.teksTombol,
    this.onTombol,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [
                  AppTheme.warnaPrimer.withValues(alpha: 0.12),
                  AppTheme.warnaSekunder.withValues(alpha: 0.12),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(
              ikon,
              size: 44,
              color: AppTheme.warnaPrimer,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            judul,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            pesan,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: AppTheme.warnaTeksRedup,
            ),
          ),
          if (teksTombol != null && onTombol != null) ...[
            const SizedBox(height: 20),
            FilledButton(
              onPressed: onTombol,
              child: Text(teksTombol!),
            ),
          ],
        ],
      ),
    );
  }
}
