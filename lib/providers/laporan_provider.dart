import 'package:flutter/foundation.dart';

import '../models/laporan_barang.dart';
import '../services/database_helper.dart';

/// Pengelola state laporan untuk seluruh aplikasi (Provider).
///
/// Semua halaman membaca data dari sini, bukan langsung ke database.
/// Dengan begitu, saat satu laporan ditambah/diubah/dihapus, semua
/// halaman yang sedang tampil ikut terbarui lewat [notifyListeners]
/// tanpa perlu memuat ulang manual.
///
/// Provider ini juga memegang keadaan antarmuka: sedang memuat,
/// pesan error, kata kunci pencarian, dan filter aktif.
class LaporanProvider extends ChangeNotifier {
  final DatabaseHelper _databaseHelper;

  /// DatabaseHelper bisa disuntikkan dari luar (misalnya saat testing),
  /// kalau tidak diisi dipakai instance bawaan.
  LaporanProvider({DatabaseHelper? databaseHelper})
      : _databaseHelper = databaseHelper ?? DatabaseHelper();

  List<LaporanBarang> _semuaLaporan = [];
  bool _sedangMemuat = false;
  String? _pesanError;
  String _kataKunci = '';
  StatusBarang? _filterStatus;
  KategoriBarang? _filterKategori;

  // ---------------------------------------------------------------------------
  // Keadaan antarmuka
  // ---------------------------------------------------------------------------

  bool get sedangMemuat => _sedangMemuat;
  String? get pesanError => _pesanError;
  String get kataKunci => _kataKunci;
  StatusBarang? get filterStatus => _filterStatus;
  KategoriBarang? get filterKategori => _filterKategori;

  /// True bila ada pencarian/filter yang sedang aktif.
  bool get adaFilterAktif =>
      _kataKunci.isNotEmpty || _filterStatus != null || _filterKategori != null;

  /// True bila database sudah punya minimal satu laporan.
  bool get adaData => _semuaLaporan.isNotEmpty;

  // ---------------------------------------------------------------------------
  // Data turunan untuk ditampilkan
  // ---------------------------------------------------------------------------

  /// Daftar laporan setelah diterapkan pencarian dan filter.
  /// Pencarian mencocokkan nama barang, ciri-ciri, dan lokasi.
  List<LaporanBarang> get daftarTampil {
    final kunci = _kataKunci.trim().toLowerCase();
    return _semuaLaporan.where((laporan) {
      final cocokKataKunci = kunci.isEmpty ||
          laporan.namaBarang.toLowerCase().contains(kunci) ||
          laporan.deskripsi.toLowerCase().contains(kunci) ||
          laporan.lokasi.toLowerCase().contains(kunci);
      final cocokStatus =
          _filterStatus == null || laporan.status == _filterStatus;
      final cocokKategori =
          _filterKategori == null || laporan.kategori == _filterKategori;
      return cocokKataKunci && cocokStatus && cocokKategori;
    }).toList();
  }

  /// Mencari satu laporan berdasarkan id (untuk halaman detail
  /// agar selalu menampilkan data versi terbaru).
  LaporanBarang? cariById(int? id) {
    if (id == null) {
      return null;
    }
    for (final laporan in _semuaLaporan) {
      if (laporan.id == id) {
        return laporan;
      }
    }
    return null;
  }

  int get totalLaporan => _semuaLaporan.length;

  int get jumlahHilang =>
      _semuaLaporan.where((l) => l.status == StatusBarang.hilang).length;

  int get jumlahDitemukan =>
      _semuaLaporan.where((l) => l.status == StatusBarang.ditemukan).length;

  int get jumlahKembali =>
      _semuaLaporan.where((l) => l.status == StatusBarang.kembali).length;

  /// Persentase laporan yang sudah kembali ke pemilik (0–100).
  /// Aman saat belum ada data: mengembalikan 0, bukan NaN.
  double get persentaseKembali {
    if (totalLaporan == 0) {
      return 0;
    }
    return jumlahKembali / totalLaporan * 100;
  }

  /// Jumlah laporan per kategori, semua kategori ikut dihitung
  /// (termasuk yang nol) agar grafik statistik lengkap.
  Map<KategoriBarang, int> get jumlahPerKategori {
    final hasil = {for (final k in KategoriBarang.values) k: 0};
    for (final laporan in _semuaLaporan) {
      hasil[laporan.kategori] = hasil[laporan.kategori]! + 1;
    }
    return hasil;
  }

  /// Jumlah laporan per status.
  Map<StatusBarang, int> get jumlahPerStatus {
    final hasil = {for (final s in StatusBarang.values) s: 0};
    for (final laporan in _semuaLaporan) {
      hasil[laporan.status] = hasil[laporan.status]! + 1;
    }
    return hasil;
  }

  /// Lokasi dengan laporan terbanyak beserta jumlahnya.
  /// Null bila belum ada data sama sekali.
  MapEntry<String, int>? get lokasiTerbanyak {
    if (_semuaLaporan.isEmpty) {
      return null;
    }
    final hitung = <String, int>{};
    for (final laporan in _semuaLaporan) {
      hitung[laporan.lokasi] = (hitung[laporan.lokasi] ?? 0) + 1;
    }
    return hitung.entries.reduce((a, b) => a.value >= b.value ? a : b);
  }

  /// Kategori dengan laporan terbanyak beserta jumlahnya.
  /// Null bila belum ada data sama sekali.
  MapEntry<KategoriBarang, int>? get kategoriTerbanyak {
    if (_semuaLaporan.isEmpty) {
      return null;
    }
    return jumlahPerKategori.entries
        .reduce((a, b) => a.value >= b.value ? a : b);
  }

  // ---------------------------------------------------------------------------
  // Memuat data
  // ---------------------------------------------------------------------------

  /// Memuat data dari database dengan indikator loading.
  /// Dipakai saat aplikasi pertama dibuka dan saat mencoba lagi
  /// setelah error.
  Future<void> muatData() async {
    _sedangMemuat = true;
    _pesanError = null;
    notifyListeners();
    try {
      _semuaLaporan = await _databaseHelper.ambilSemuaLaporan();
    } catch (_) {
      _pesanError = 'Gagal memuat data laporan. Periksa lalu coba lagi ya.';
    } finally {
      _sedangMemuat = false;
      notifyListeners();
    }
  }

  /// Memuat ulang data tanpa indikator loading layar penuh.
  /// Dipakai setelah tambah/ubah/hapus dan pull-to-refresh,
  /// supaya daftar tidak berkedip jadi spinner.
  Future<void> segarkan() async {
    try {
      _semuaLaporan = await _databaseHelper.ambilSemuaLaporan();
      _pesanError = null;
    } catch (_) {
      _pesanError = 'Gagal memuat data laporan. Periksa lalu coba lagi ya.';
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Operasi CRUD
  // ---------------------------------------------------------------------------

  /// Menambah laporan baru. Mengembalikan true bila berhasil.
  Future<bool> tambah(LaporanBarang laporan) async {
    try {
      await _databaseHelper.tambahLaporan(laporan);
      await segarkan();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mengubah laporan yang sudah ada. Mengembalikan true bila berhasil.
  Future<bool> ubah(LaporanBarang laporan) async {
    try {
      await _databaseHelper.ubahLaporan(laporan);
      await segarkan();
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Mengubah status laporan (Hilang → Ditemukan → Sudah Kembali).
  Future<bool> ubahStatus(LaporanBarang laporan, StatusBarang statusBaru) {
    return ubah(laporan.copyWith(status: statusBaru));
  }

  /// Menghapus laporan. Mengembalikan true bila berhasil.
  Future<bool> hapus(int id) async {
    try {
      await _databaseHelper.hapusLaporan(id);
      await segarkan();
      return true;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Pencarian & filter
  // ---------------------------------------------------------------------------

  void aturKataKunci(String kataKunci) {
    _kataKunci = kataKunci;
    notifyListeners();
  }

  void aturFilterStatus(StatusBarang? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void aturFilterKategori(KategoriBarang? kategori) {
    _filterKategori = kategori;
    notifyListeners();
  }

  /// Mengosongkan pencarian dan semua filter.
  void resetFilter() {
    _kataKunci = '';
    _filterStatus = null;
    _filterKategori = null;
    notifyListeners();
  }
}
