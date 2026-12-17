import 'package:flutter/material.dart';

/// Kategori barang yang bisa dilaporkan di LoFo.
///
/// Kategori dibuat sebagai enum (bukan teks bebas) supaya pilihan di form
/// selalu konsisten, dan setiap kategori bisa membawa ikon serta warnanya
/// sendiri untuk ditampilkan di seluruh aplikasi.
enum KategoriBarang {
  dompet,
  elektronik,
  dokumen,
  kunci,
  pakaian,
  tas,
  lainnya,
}

/// Extension berisi tampilan (label, ikon, warna) untuk tiap kategori.
/// Dengan cara ini, layar mana pun cukup membaca `kategori.ikon` dan
/// `kategori.warna` tanpa menulis ulang percabangan if-else.
extension KategoriBarangX on KategoriBarang {
  /// Nama kategori yang ditampilkan ke pengguna.
  String get label {
    switch (this) {
      case KategoriBarang.dompet:
        return 'Dompet';
      case KategoriBarang.elektronik:
        return 'Elektronik';
      case KategoriBarang.dokumen:
        return 'Dokumen & KTM';
      case KategoriBarang.kunci:
        return 'Kunci';
      case KategoriBarang.pakaian:
        return 'Pakaian';
      case KategoriBarang.tas:
        return 'Tas';
      case KategoriBarang.lainnya:
        return 'Lainnya';
    }
  }

  /// Versi pendek label untuk ruang sempit seperti grid pilihan kategori.
  String get labelSingkat {
    switch (this) {
      case KategoriBarang.dokumen:
        return 'Dokumen';
      default:
        return label;
    }
  }

  /// Ikon Material yang mewakili kategori.
  IconData get ikon {
    switch (this) {
      case KategoriBarang.dompet:
        return Icons.account_balance_wallet_rounded;
      case KategoriBarang.elektronik:
        return Icons.smartphone_rounded;
      case KategoriBarang.dokumen:
        return Icons.badge_rounded;
      case KategoriBarang.kunci:
        return Icons.key_rounded;
      case KategoriBarang.pakaian:
        return Icons.checkroom_rounded;
      case KategoriBarang.tas:
        return Icons.backpack_rounded;
      case KategoriBarang.lainnya:
        return Icons.category_rounded;
    }
  }

  /// Warna khas kategori, dipakai untuk ikon dan grafik statistik.
  Color get warna {
    switch (this) {
      case KategoriBarang.dompet:
        return const Color(0xFFB45309);
      case KategoriBarang.elektronik:
        return const Color(0xFF4F46E5);
      case KategoriBarang.dokumen:
        return const Color(0xFF0F766E);
      case KategoriBarang.kunci:
        return const Color(0xFFEA580C);
      case KategoriBarang.pakaian:
        return const Color(0xFFDB2777);
      case KategoriBarang.tas:
        return const Color(0xFF7C3AED);
      case KategoriBarang.lainnya:
        return const Color(0xFF64748B);
    }
  }

  /// Mengubah teks dari database kembali menjadi enum.
  /// Jika teks tidak dikenal (misalnya data lama), dipakai [lainnya]
  /// supaya aplikasi tidak crash.
  static KategoriBarang dariNama(String nama) {
    for (final kategori in KategoriBarang.values) {
      if (kategori.name == nama) {
        return kategori;
      }
    }
    return KategoriBarang.lainnya;
  }
}

/// Status perjalanan sebuah laporan barang.
///
/// Urutan enum ini sengaja mengikuti alur nyata di lapangan:
/// barang dilaporkan [hilang], lalu ada yang [ditemukan],
/// dan akhirnya [kembali] ke pemiliknya. Urutan ini juga dipakai
/// untuk menggambar timeline status di halaman detail.
enum StatusBarang {
  hilang,
  ditemukan,
  kembali,
}

/// Extension tampilan untuk tiap status barang.
extension StatusBarangX on StatusBarang {
  /// Nama status yang ditampilkan ke pengguna.
  String get label {
    switch (this) {
      case StatusBarang.hilang:
        return 'Hilang';
      case StatusBarang.ditemukan:
        return 'Ditemukan';
      case StatusBarang.kembali:
        return 'Sudah Kembali';
    }
  }

  /// Warna status: oranye untuk hilang (perlu perhatian),
  /// emerald untuk ditemukan (kabar baik), biru untuk sudah kembali
  /// (urusan selesai).
  Color get warna {
    switch (this) {
      case StatusBarang.hilang:
        return const Color(0xFFF97316);
      case StatusBarang.ditemukan:
        return const Color(0xFF0E9F6E);
      case StatusBarang.kembali:
        return const Color(0xFF2563EB);
    }
  }

  /// Ikon yang mewakili status.
  IconData get ikon {
    switch (this) {
      case StatusBarang.hilang:
        return Icons.search_rounded;
      case StatusBarang.ditemukan:
        return Icons.check_circle_rounded;
      case StatusBarang.kembali:
        return Icons.celebration_rounded;
    }
  }

  /// Penjelasan singkat status, ditampilkan saat mengubah status.
  String get deskripsi {
    switch (this) {
      case StatusBarang.hilang:
        return 'Barang belum ditemukan, masih dicari pemiliknya.';
      case StatusBarang.ditemukan:
        return 'Barang sudah ditemukan dan diamankan penemu.';
      case StatusBarang.kembali:
        return 'Barang sudah kembali ke tangan pemiliknya.';
    }
  }

  /// Mengubah teks dari database kembali menjadi enum,
  /// dengan fallback [hilang] bila teks tidak dikenal.
  static StatusBarang dariNama(String nama) {
    for (final status in StatusBarang.values) {
      if (status.name == nama) {
        return status;
      }
    }
    return StatusBarang.hilang;
  }
}

/// Daftar lokasi di area kampus yang bisa dipilih saat melapor.
/// Dibatasi pilihan (bukan teks bebas) supaya data rapi dan
/// statistik lokasi terbanyak bisa dihitung dengan benar.
const List<String> daftarLokasiKampus = [
  'Gedung Kuliah',
  'Perpustakaan',
  'Masjid Kampus',
  'Kantin',
  'Parkiran',
  'Laboratorium',
  'Aula',
  'Lainnya',
];

/// Model data satu laporan barang hilang/temuan.
///
/// Class ini adalah "cetak biru" data LoFo: semua layar dan database
/// berbicara memakai class ini, bukan Map mentah, sehingga kesalahan
/// nama field ketahuan saat compile, bukan saat aplikasi berjalan.
class LaporanBarang {
  /// ID dari database. Null berarti laporan belum tersimpan.
  final int? id;

  /// Nama barang, misalnya "Dompet Kulit Cokelat".
  final String namaBarang;

  /// Kategori barang.
  final KategoriBarang kategori;

  /// Status terkini laporan.
  final StatusBarang status;

  /// Lokasi barang hilang/ditemukan (salah satu [daftarLokasiKampus]).
  final String lokasi;

  /// Tanggal kejadian (hilang/ditemukan).
  final DateTime tanggal;

  /// Ciri-ciri barang untuk membantu identifikasi.
  final String deskripsi;

  /// Nama orang yang melapor.
  final String namaPelapor;

  /// Nomor kontak (WhatsApp) pelapor.
  final String kontak;

  const LaporanBarang({
    this.id,
    required this.namaBarang,
    required this.kategori,
    required this.status,
    required this.lokasi,
    required this.tanggal,
    required this.deskripsi,
    required this.namaPelapor,
    required this.kontak,
  });

  /// Mengubah object menjadi Map untuk disimpan ke SQLite.
  ///
  /// SQLite tidak mengenal enum dan DateTime, jadi keduanya diubah
  /// menjadi teks: enum memakai `.name`, tanggal memakai format
  /// ISO 8601 yang bisa dibaca kembali persis sama.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_barang': namaBarang,
      'kategori': kategori.name,
      'status': status.name,
      'lokasi': lokasi,
      'tanggal': tanggal.toIso8601String(),
      'deskripsi': deskripsi,
      'nama_pelapor': namaPelapor,
      'kontak': kontak,
    };
  }

  /// Membangun object dari satu baris data SQLite.
  factory LaporanBarang.fromMap(Map<String, dynamic> map) {
    return LaporanBarang(
      id: map['id'] as int?,
      namaBarang: map['nama_barang'] as String,
      kategori: KategoriBarangX.dariNama(map['kategori'] as String),
      status: StatusBarangX.dariNama(map['status'] as String),
      lokasi: map['lokasi'] as String,
      tanggal: DateTime.parse(map['tanggal'] as String),
      deskripsi: map['deskripsi'] as String,
      namaPelapor: map['nama_pelapor'] as String,
      kontak: map['kontak'] as String,
    );
  }

  /// Membuat salinan laporan dengan sebagian field diganti.
  ///
  /// Dipakai misalnya saat status berubah: cukup
  /// `laporan.copyWith(status: StatusBarang.ditemukan)` tanpa
  /// menulis ulang semua field lain.
  LaporanBarang copyWith({
    int? id,
    String? namaBarang,
    KategoriBarang? kategori,
    StatusBarang? status,
    String? lokasi,
    DateTime? tanggal,
    String? deskripsi,
    String? namaPelapor,
    String? kontak,
  }) {
    return LaporanBarang(
      id: id ?? this.id,
      namaBarang: namaBarang ?? this.namaBarang,
      kategori: kategori ?? this.kategori,
      status: status ?? this.status,
      lokasi: lokasi ?? this.lokasi,
      tanggal: tanggal ?? this.tanggal,
      deskripsi: deskripsi ?? this.deskripsi,
      namaPelapor: namaPelapor ?? this.namaPelapor,
      kontak: kontak ?? this.kontak,
    );
  }
}
