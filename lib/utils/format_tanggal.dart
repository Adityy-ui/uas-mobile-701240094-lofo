// Kumpulan fungsi format tanggal Bahasa Indonesia.
//
// Ditulis manual (tanpa paket intl) supaya aplikasi tidak bergantung
// pada inisialisasi locale dan hasilnya selalu sama di semua HP.

const List<String> _namaHari = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _namaBulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _namaBulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Format lengkap, contoh: "Senin, 15 Desember 2026".
/// Dipakai di halaman detail dan form.
String formatTanggalIndonesia(DateTime tanggal) {
  final hari = _namaHari[tanggal.weekday - 1];
  final bulan = _namaBulan[tanggal.month - 1];
  return '$hari, ${tanggal.day} $bulan ${tanggal.year}';
}

/// Format singkat, contoh: "15 Des 2026".
String formatTanggalSingkat(DateTime tanggal) {
  final bulan = _namaBulanSingkat[tanggal.month - 1];
  return '${tanggal.day} $bulan ${tanggal.year}';
}

/// Label relatif yang mudah dibaca di kartu laporan,
/// contoh: "Hari ini", "Kemarin", "3 hari lalu".
/// Untuk kejadian seminggu atau lebih, dipakai format singkat.
String labelTanggalRelatif(DateTime tanggal) {
  final sekarang = DateTime.now();
  final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
  final hariKejadian = DateTime(tanggal.year, tanggal.month, tanggal.day);
  final selisihHari = hariIni.difference(hariKejadian).inDays;

  if (selisihHari <= 0) {
    return 'Hari ini';
  }
  if (selisihHari == 1) {
    return 'Kemarin';
  }
  if (selisihHari < 7) {
    return '$selisihHari hari lalu';
  }
  return formatTanggalSingkat(tanggal);
}
