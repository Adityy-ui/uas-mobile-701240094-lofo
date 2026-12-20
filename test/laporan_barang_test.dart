import 'package:flutter_test/flutter_test.dart';
import 'package:lofo/models/laporan_barang.dart';

/// Unit test untuk model [LaporanBarang].
///
/// Test ini murni menguji logika model (tanpa database dan tanpa
/// emulator), jadi cepat dan selalu bisa dijalankan dengan
/// perintah `flutter test`.
void main() {
  group('LaporanBarang', () {
    final contoh = LaporanBarang(
      id: 7,
      namaBarang: 'Dompet Kulit Cokelat',
      kategori: KategoriBarang.dompet,
      status: StatusBarang.ditemukan,
      lokasi: 'Kantin',
      tanggal: DateTime(2026, 12, 15, 10, 30),
      deskripsi: 'Dompet kulit cokelat berisi KTP dan kartu ATM.',
      namaPelapor: 'Salsabila Nadhira',
      kontak: '082198765432',
    );

    test('toMap lalu fromMap mempertahankan semua field', () {
      final hasil = LaporanBarang.fromMap(contoh.toMap());

      expect(hasil.id, contoh.id);
      expect(hasil.namaBarang, contoh.namaBarang);
      expect(hasil.kategori, contoh.kategori);
      expect(hasil.status, contoh.status);
      expect(hasil.lokasi, contoh.lokasi);
      expect(hasil.tanggal, contoh.tanggal);
      expect(hasil.deskripsi, contoh.deskripsi);
      expect(hasil.namaPelapor, contoh.namaPelapor);
      expect(hasil.kontak, contoh.kontak);
    });

    test('dariNama mengenali nama enum yang valid', () {
      expect(
        KategoriBarangX.dariNama('elektronik'),
        KategoriBarang.elektronik,
      );
      expect(StatusBarangX.dariNama('kembali'), StatusBarang.kembali);
    });

    test('dariNama memakai fallback untuk teks tidak dikenal', () {
      expect(
        KategoriBarangX.dariNama('kategori-aneh'),
        KategoriBarang.lainnya,
      );
      expect(StatusBarangX.dariNama('status-aneh'), StatusBarang.hilang);
    });

    test('copyWith hanya mengubah field yang diminta', () {
      final berubah = contoh.copyWith(status: StatusBarang.kembali);

      expect(berubah.status, StatusBarang.kembali);
      expect(berubah.id, contoh.id);
      expect(berubah.namaBarang, contoh.namaBarang);
      expect(berubah.kategori, contoh.kategori);
      expect(berubah.lokasi, contoh.lokasi);
      expect(berubah.kontak, contoh.kontak);
    });
  });
}
