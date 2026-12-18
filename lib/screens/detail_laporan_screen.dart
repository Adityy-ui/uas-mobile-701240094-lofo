import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/laporan_barang.dart';
import '../providers/laporan_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format_tanggal.dart';
import '../utils/transisi.dart';
import '../widgets/badge_status.dart';
import 'form_laporan_screen.dart';

/// Halaman detail satu laporan barang.
///
/// Menampilkan header gradien berwarna status, timeline perjalanan
/// status (Hilang → Ditemukan → Sudah Kembali), ciri-ciri barang,
/// info pelapor dengan tombol salin kontak, serta aksi ubah status,
/// edit, dan hapus (dengan dialog konfirmasi).
///
/// Data selalu diambil versi terbaru dari provider berdasarkan id,
/// jadi setelah status diubah atau laporan diedit, halaman ini
/// langsung menampilkan data paling baru.
class DetailLaporanScreen extends StatelessWidget {
  final LaporanBarang laporan;

  const DetailLaporanScreen({super.key, required this.laporan});

  @override
  Widget build(BuildContext context) {
    // Ambil versi terbaru dari provider; bila tidak ketemu
    // (misalnya baru saja dihapus), pakai data awal.
    final provider = context.watch<LaporanProvider>();
    final data = provider.cariById(laporan.id) ?? laporan;

    return Scaffold(
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          _header(context, data),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _kartuTimeline(data),
                const SizedBox(height: 16),
                _kartuDeskripsi(data),
                const SizedBox(height: 16),
                _kartuInfo(context, data),
                const SizedBox(height: 24),
                _tombolAksi(context, data),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Header gradien berwarna status
  // ---------------------------------------------------------------------------

  Widget _header(BuildContext context, LaporanBarang data) {
    final paddingAtas = MediaQuery.of(context).padding.top;
    final warnaGelap = Color.lerp(data.status.warna, Colors.black, 0.28)!;

    return Container(
      padding: EdgeInsets.fromLTRB(20, paddingAtas + 14, 20, 26),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [warnaGelap, data.status.warna],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(32),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Material(
              color: Colors.white.withValues(alpha: 0.2),
              shape: const CircleBorder(),
              child: IconButton(
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                ),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Hero(
            tag: 'ikon-laporan-${data.id ?? data.namaBarang}',
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Icon(
                data.kategori.ikon,
                size: 38,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            data.namaBarang,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              BadgeStatus(status: data.status, terang: true),
              const SizedBox(width: 10),
              Icon(
                Icons.location_on_rounded,
                size: 15,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 3),
              Flexible(
                child: Text(
                  data.lokasi,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_month_rounded,
                size: 15,
                color: Colors.white.withValues(alpha: 0.9),
              ),
              const SizedBox(width: 5),
              Text(
                formatTanggalIndonesia(data.tanggal),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: Colors.white.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Timeline status
  // ---------------------------------------------------------------------------

  Widget _kartuTimeline(LaporanBarang data) {
    final indeksSaatIni = data.status.index;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Perjalanan Status',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < StatusBarang.values.length; i++) ...[
                if (i > 0)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 17),
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: i <= indeksSaatIni
                              ? StatusBarang.values[i].warna
                              : AppTheme.warnaBorder,
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                    ),
                  ),
                _titikTimeline(
                  status: StatusBarang.values[i],
                  tercapai: i <= indeksSaatIni,
                  sudahLewat: i < indeksSaatIni,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  /// Satu titik pada timeline: lingkaran ikon + label di bawahnya.
  Widget _titikTimeline({
    required StatusBarang status,
    required bool tercapai,
    required bool sudahLewat,
  }) {
    return SizedBox(
      width: 82,
      child: Column(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tercapai ? status.warna : AppTheme.warnaBorder,
              shape: BoxShape.circle,
            ),
            child: Icon(
              sudahLewat ? Icons.check_rounded : status.ikon,
              size: 19,
              color: tercapai ? Colors.white : AppTheme.warnaTeksRedup,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            status.label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: tercapai ? FontWeight.w800 : FontWeight.w500,
              color: tercapai ? AppTheme.warnaTeks : AppTheme.warnaTeksRedup,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Deskripsi dan info pelapor
  // ---------------------------------------------------------------------------

  Widget _kartuDeskripsi(LaporanBarang data) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ciri-ciri Barang',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.warnaTeks,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            data.deskripsi,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.6,
              color: AppTheme.warnaTeks,
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuInfo(BuildContext context, LaporanBarang data) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.dekorasiKartu(),
      child: Column(
        children: [
          _barisInfo(
            ikon: data.kategori.ikon,
            warna: data.kategori.warna,
            label: 'Kategori',
            nilai: data.kategori.label,
          ),
          const Divider(height: 28),
          _barisInfo(
            ikon: Icons.location_on_rounded,
            warna: AppTheme.warnaPrimer,
            label: 'Lokasi',
            nilai: data.lokasi,
          ),
          const Divider(height: 28),
          _barisInfo(
            ikon: Icons.person_rounded,
            warna: AppTheme.warnaPrimer,
            label: 'Pelapor',
            nilai: data.namaPelapor,
          ),
          const Divider(height: 28),
          Row(
            children: [
              _ikonInfo(Icons.phone_rounded, AppTheme.warnaSekunder),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Kontak WhatsApp',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.warnaTeksRedup,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      data.kontak,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.warnaTeks,
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () => _salinKontak(context, data.kontak),
                icon: const Icon(Icons.content_copy_rounded, size: 16),
                label: const Text('Salin'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _barisInfo({
    required IconData ikon,
    required Color warna,
    required String label,
    required String nilai,
  }) {
    return Row(
      children: [
        _ikonInfo(ikon, warna),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.warnaTeksRedup,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                nilai,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.warnaTeks,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _ikonInfo(IconData ikon, Color warna) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: warna.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(ikon, size: 21, color: warna),
    );
  }

  Future<void> _salinKontak(BuildContext context, String kontak) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: kontak));
    messenger.showSnackBar(
      const SnackBar(content: Text('Nomor kontak disalin')),
    );
  }

  // ---------------------------------------------------------------------------
  // Tombol aksi: ubah status, edit, hapus
  // ---------------------------------------------------------------------------

  Widget _tombolAksi(BuildContext context, LaporanBarang data) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _pilihStatusBaru(context, data),
            icon: const Icon(Icons.swap_horiz_rounded),
            label: const Text('Ubah Status'),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    ruteGeserBawah(FormLaporanScreen(laporanAwal: data)),
                  );
                },
                icon: const Icon(Icons.edit_rounded, size: 18),
                label: const Text('Edit'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _konfirmasiHapus(context, data),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFDC2626),
                  side: const BorderSide(color: Color(0xFFF3C2C2)),
                ),
                icon: const Icon(Icons.delete_rounded, size: 18),
                label: const Text('Hapus'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// Lembar bawah (bottom sheet) untuk memilih status baru.
  void _pilihStatusBaru(BuildContext context, LaporanBarang data) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (konteksSheet) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppTheme.warnaBorder,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                const Text(
                  'Ubah Status Laporan',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.warnaTeks,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Pilih status terbaru untuk barang ini.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppTheme.warnaTeksRedup,
                  ),
                ),
                const SizedBox(height: 16),
                for (final status in StatusBarang.values) ...[
                  _pilihanStatus(context, konteksSheet, data, status),
                  const SizedBox(height: 10),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  /// Satu baris pilihan status di bottom sheet.
  Widget _pilihanStatus(
    BuildContext context,
    BuildContext konteksSheet,
    LaporanBarang data,
    StatusBarang status,
  ) {
    final saatIni = status == data.status;

    return Material(
      color: saatIni
          ? status.warna.withValues(alpha: 0.1)
          : AppTheme.warnaLatar,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          if (saatIni) {
            Navigator.of(konteksSheet).pop();
            return;
          }
          final provider = context.read<LaporanProvider>();
          final messenger = ScaffoldMessenger.of(context);
          final berhasil = await provider.ubahStatus(data, status);
          if (!konteksSheet.mounted) {
            return;
          }
          Navigator.of(konteksSheet).pop();
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                berhasil
                    ? 'Status diubah menjadi ${status.label}'
                    : 'Gagal mengubah status, coba lagi ya',
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: saatIni ? status.warna : AppTheme.warnaBorder,
              width: saatIni ? 1.6 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: status.warna.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(status.ikon, size: 22, color: status.warna),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.label,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.warnaTeks,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      status.deskripsi,
                      style: const TextStyle(
                        fontSize: 12.5,
                        height: 1.4,
                        color: AppTheme.warnaTeksRedup,
                      ),
                    ),
                  ],
                ),
              ),
              if (saatIni)
                Icon(
                  Icons.check_circle_rounded,
                  color: status.warna,
                  size: 24,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// Dialog konfirmasi sebelum menghapus laporan.
  Future<void> _konfirmasiHapus(
    BuildContext context,
    LaporanBarang data,
  ) async {
    final provider = context.read<LaporanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final yakin = await showDialog<bool>(
      context: context,
      builder: (konteksDialog) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Hapus laporan ini?',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          content: Text(
            'Laporan "${data.namaBarang}" akan dihapus permanen '
            'dan tidak bisa dikembalikan.',
            style: const TextStyle(height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(konteksDialog).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(konteksDialog).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
              ),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (yakin != true || data.id == null) {
      return;
    }

    final berhasil = await provider.hapus(data.id!);
    if (!context.mounted) {
      return;
    }
    if (berhasil) {
      navigator.pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Laporan dihapus')),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menghapus, coba lagi ya')),
      );
    }
  }
}
