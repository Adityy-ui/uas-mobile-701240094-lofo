# LoFo — Lost and Found Kampus

> **Hilang? Tenang, ketemu lagi.**
> LoFo adalah singkatan dari *Lost and Found*.

LoFo adalah aplikasi mobile untuk melaporkan barang hilang dan barang
temuan di lingkungan kampus. Mahasiswa yang kehilangan barang (KTM,
dompet, kunci, payung, charger, dan lain-lain) atau menemukan barang
orang lain dapat membuat laporan terstruktur berisi nama barang,
kategori, lokasi, ciri-ciri, dan kontak pelapor. Setiap laporan
bergerak melalui alur status **Hilang → Ditemukan → Sudah Kembali**,
sehingga proses pencarian terpantau jelas dan tidak lagi tenggelam
di grup chat.

## Identitas

| | |
|---|---|
| Nama | Aditiya |
| NIM | 701240094 |
| Kelas | SI 5D |
| Program Studi | Sistem Informasi, UIN Sulthan Thaha Saifuddin Jambi |
| Mata Kuliah | Pemrograman Mobile (SIF65005) |
| Dosen Pengampu | Ahmad Nasukha, S.Hum., M.S.I |

## Masalah yang Diselesaikan

Barang mahasiswa hilang di kampus hampir setiap minggu, tetapi
laporannya hanya disebar lewat grup WhatsApp dan cepat tenggelam oleh
pesan lain. Tidak ada catatan terstruktur tentang barang apa yang
hilang, di mana, siapa yang menemukan, dan apakah barang sudah kembali
ke pemiliknya. LoFo mencatat semuanya dalam satu aplikasi: laporan
terstruktur, alur status yang jelas, pencarian dan filter, serta
statistik persentase barang yang berhasil kembali.

## Fitur

- **Lapor barang** — form laporan kehilangan/temuan dengan validasi
  lengkap (nama barang, kategori, lokasi, tanggal, ciri-ciri, nama
  pelapor, kontak WhatsApp).
- **CRUD lengkap** — tambah, lihat, ubah, dan hapus laporan, dengan
  dialog konfirmasi sebelum menghapus.
- **Alur status** — Hilang → Ditemukan → Sudah Kembali, divisualkan
  sebagai timeline di halaman detail dan diubah lewat bottom sheet.
- **Pencarian & filter** — cari berdasarkan nama barang, ciri-ciri,
  atau lokasi; filter berdasarkan status dan kategori.
- **Statistik** — persentase barang kembali, ringkasan per status,
  grafik batang laporan per kategori, dan insight lokasi/kategori
  terbanyak.
- **Kontak pelapor** — nomor WhatsApp pelapor siap disalin sekali ketuk.
- **Penyimpanan permanen** — data tersimpan di database SQLite di
  dalam HP, tetap ada setelah aplikasi ditutup.
- **Antarmuka modern** — Material 3, navigasi floating pill dengan
  indikator bergeser, transisi halaman halus, animasi daftar
  berjenjang (staggered), dan Hero animation ikon kategori.
- **Keadaan antarmuka lengkap** — loading, kosong (empty state), dan
  galat (error state) ditangani di semua halaman data.

## Screenshot

| Beranda | Detail Laporan | Form Laporan |
|---|---|---|
| ![Beranda](screenshots/beranda.png) | ![Detail](screenshots/detail.png) | ![Form](screenshots/form.png) |

| Statistik | Tentang |
|---|---|
| ![Statistik](screenshots/statistik.png) | ![Tentang](screenshots/tentang.png) |

## Teknologi dan Paket

- **Flutter 3.x** dan **Dart 3.x** (null safety, Material 3)
- **provider** — state management
- **sqflite** — database SQLite lokal
- **path** — menentukan jalur file database
- **google_fonts** — font Plus Jakarta Sans
- **flutter_launcher_icons** (dev) — membuat ikon aplikasi
- **flutter_lints** (dev) — aturan kualitas kode

Struktur folder:

```
lib/
├── main.dart                  # titik masuk aplikasi
├── models/                    # model data (LaporanBarang, enum)
├── services/                  # database SQLite
├── providers/                 # state management (Provider)
├── theme/                     # warna, gradien, tema Material 3
├── utils/                     # format tanggal, transisi halaman
├── screens/                   # halaman-halaman aplikasi
└── widgets/                   # komponen UI yang dipakai ulang
```

## Cara Menjalankan

Pastikan Flutter SDK sudah terpasang (`flutter doctor` bersih), lalu:

```bash
# 1. Masuk ke folder proyek
cd lofo

# 2. Unduh semua paket
flutter pub get

# 3. Buat ikon aplikasi dari assets/images/icon.png
dart run flutter_launcher_icons

# 4. Jalankan di HP/emulator yang terhubung
flutter run
```

Perintah lain:

```bash
flutter analyze          # memeriksa kualitas kode (harus tanpa error)
flutter test             # menjalankan unit test model
flutter build apk --release   # membuat APK release
```

APK hasil build ada di `build/app/outputs/flutter-apk/app-release.apk`.

## Unduhan dan Video

- **APK Release:** [Unduh LoFo v1.0.0](https://github.com/Adityy-ui/uas-mobile-701240094-lofo/releases/tag/v1.0.0)
- **Video Penjelasan:** menyusul, diunggah sebelum batas pengumpulan 21 Desember 2026

## Catatan Pemakaian AI

Sesuai ketentuan tugas, bagian yang dibantu alat AI dicatat di sini dan
di laporan: penyusunan struktur proyek, penulisan kode awal halaman
dan widget, serta penyusunan dokumentasi. Seluruh kode telah dipelajari,
dipahami, dan dapat dijelaskan oleh penulis.

## Kredit

- Ikon aplikasi dibuat khusus untuk LoFo.
- Font Plus Jakarta Sans oleh Tokotype, dipakai melalui paket
  google_fonts.
- Ikon antarmuka memakai Material Icons bawaan Flutter.
