import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/laporan_barang.dart';

/// Pengelola database SQLite LoFo.
///
/// Class ini memakai pola singleton: hanya ada satu koneksi database
/// selama aplikasi berjalan, supaya tidak ada dua koneksi yang berebut
/// menulis file yang sama. Semua operasi CRUD laporan melewati sini.
///
/// Error tidak ditangkap di lapisan ini; exception dibiarkan naik ke
/// provider yang bertugas menampilkan keadaan error ke pengguna.
class DatabaseHelper {
  DatabaseHelper._internal();

  static final DatabaseHelper _instance = DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  static Database? _database;

  /// Koneksi database, dibuka sekali lalu dipakai ulang (lazy init).
  Future<Database> get database async {
    _database ??= await _bukaDatabase();
    return _database!;
  }

  Future<Database> _bukaDatabase() async {
    final folderDatabase = await getDatabasesPath();
    final jalurFile = p.join(folderDatabase, 'lofo.db');

    return openDatabase(
      jalurFile,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE laporan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nama_barang TEXT NOT NULL,
            kategori TEXT NOT NULL,
            status TEXT NOT NULL,
            lokasi TEXT NOT NULL,
            tanggal TEXT NOT NULL,
            deskripsi TEXT NOT NULL,
            nama_pelapor TEXT NOT NULL,
            kontak TEXT NOT NULL
          )
        ''');
        await _isiDataContoh(db);
      },
    );
  }

  /// Data contoh saat aplikasi pertama kali dipasang, supaya pengguna
  /// langsung melihat cara kerja LoFo dan tidak disambut layar kosong.
  /// Tanggal dibuat relatif terhadap hari ini agar selalu terasa baru.
  Future<void> _isiDataContoh(Database db) async {
    final sekarang = DateTime.now();
    DateTime hariLalu(int hari) => sekarang.subtract(Duration(days: hari));

    final contoh = <LaporanBarang>[
      LaporanBarang(
        namaBarang: 'Dompet Kulit Cokelat',
        kategori: KategoriBarang.dompet,
        status: StatusBarang.ditemukan,
        lokasi: 'Kantin',
        tanggal: hariLalu(0),
        deskripsi:
            'Dompet kulit warna cokelat berisi KTP dan beberapa kartu. '
            'Ditemukan di meja dekat kasir kantin, sekarang diamankan '
            'di kasir.',
        namaPelapor: 'Salsabila Nadhira',
        kontak: '082198765432',
      ),
      LaporanBarang(
        namaBarang: 'KTM Mahasiswa',
        kategori: KategoriBarang.dokumen,
        status: StatusBarang.hilang,
        lokasi: 'Perpustakaan',
        tanggal: hariLalu(1),
        deskripsi:
            'Kartu tanda mahasiswa warna biru, ada stiker kecil di pojok '
            'kanan bawah. Terakhir dipakai untuk masuk perpustakaan '
            'sekitar jam 10 pagi.',
        namaPelapor: 'Rizky Pratama',
        kontak: '081234567890',
      ),
      LaporanBarang(
        namaBarang: 'Kunci Motor Honda',
        kategori: KategoriBarang.kunci,
        status: StatusBarang.hilang,
        lokasi: 'Parkiran',
        tanggal: hariLalu(2),
        deskripsi:
            'Kunci motor dengan gantungan kunci karet warna merah. '
            'Hilang di sekitar area parkiran motor gedung B.',
        namaPelapor: 'Fajar Ramadhan',
        kontak: '085267891234',
      ),
      LaporanBarang(
        namaBarang: 'Payung Lipat Biru',
        kategori: KategoriBarang.lainnya,
        status: StatusBarang.ditemukan,
        lokasi: 'Masjid Kampus',
        tanggal: hariLalu(3),
        deskripsi:
            'Payung lipat warna biru tua tertinggal di rak sepatu masjid '
            'setelah salat Jumat. Sekarang disimpan di ruang takmir.',
        namaPelapor: 'Nur Aisyah',
        kontak: '081345678901',
      ),
      LaporanBarang(
        namaBarang: 'Charger HP USB-C',
        kategori: KategoriBarang.elektronik,
        status: StatusBarang.hilang,
        lokasi: 'Gedung Kuliah',
        tanggal: hariLalu(4),
        deskripsi:
            'Charger HP kabel USB-C warna putih, kepala charger ada retak '
            'kecil di sisi kiri. Tertinggal di ruang kelas 2.3 setelah '
            'kuliah pagi.',
        namaPelapor: 'Dimas Aditya',
        kontak: '089512345678',
      ),
      LaporanBarang(
        namaBarang: 'Tas Ransel Hitam',
        kategori: KategoriBarang.tas,
        status: StatusBarang.kembali,
        lokasi: 'Aula',
        tanggal: hariLalu(6),
        deskripsi:
            'Tas ransel hitam berisi buku catatan dan botol minum. '
            'Sudah diambil pemiliknya di sekretariat BEM.',
        namaPelapor: 'Putri Ayu Lestari',
        kontak: '087812349876',
      ),
    ];

    for (final laporan in contoh) {
      await db.insert('laporan', laporan.toMap());
    }
  }

  /// Menambah laporan baru. Mengembalikan id baris yang tersimpan.
  Future<int> tambahLaporan(LaporanBarang laporan) async {
    final db = await database;
    return db.insert('laporan', laporan.toMap());
  }

  /// Mengambil semua laporan, terbaru di atas.
  Future<List<LaporanBarang>> ambilSemuaLaporan() async {
    final db = await database;
    final hasil = await db.query(
      'laporan',
      orderBy: 'tanggal DESC, id DESC',
    );
    return hasil.map(LaporanBarang.fromMap).toList();
  }

  /// Mengubah laporan yang sudah ada berdasarkan id-nya.
  Future<int> ubahLaporan(LaporanBarang laporan) async {
    final db = await database;
    return db.update(
      'laporan',
      laporan.toMap(),
      where: 'id = ?',
      whereArgs: [laporan.id],
    );
  }

  /// Menghapus laporan berdasarkan id.
  Future<int> hapusLaporan(int id) async {
    final db = await database;
    return db.delete(
      'laporan',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
