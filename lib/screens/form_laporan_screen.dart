import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/laporan_barang.dart';
import '../providers/laporan_provider.dart';
import '../theme/app_theme.dart';
import '../utils/format_tanggal.dart';
import '../widgets/badge_status.dart';

/// Halaman form tambah/ubah laporan barang.
///
/// Satu form dipakai untuk dua keperluan: bila [laporanAwal] kosong
/// berarti membuat laporan baru (dengan pilihan "Saya Kehilangan"
/// atau "Saya Menemukan"), bila terisi berarti mengubah laporan yang
/// sudah ada. Status pada mode ubah tidak diubah dari sini, melainkan
/// dari halaman detail, supaya alur status tetap jelas.
///
/// Semua field divalidasi sebelum disimpan: nama barang, kategori,
/// lokasi, ciri-ciri, nama pelapor, dan nomor kontak.
class FormLaporanScreen extends StatefulWidget {
  final LaporanBarang? laporanAwal;

  const FormLaporanScreen({super.key, this.laporanAwal});

  @override
  State<FormLaporanScreen> createState() => _FormLaporanScreenState();
}

class _FormLaporanScreenState extends State<FormLaporanScreen> {
  final _kunciForm = GlobalKey<FormState>();

  late final TextEditingController _kontrolerNamaBarang;
  late final TextEditingController _kontrolerDeskripsi;
  late final TextEditingController _kontrolerNamaPelapor;
  late final TextEditingController _kontrolerKontak;
  late final TextEditingController _kontrolerTanggal;

  /// Status awal untuk laporan baru: hilang atau ditemukan.
  StatusBarang _jenisLaporan = StatusBarang.hilang;

  KategoriBarang? _kategoriTerpilih;
  String? _lokasiTerpilih;
  DateTime _tanggal = DateTime.now();
  bool _kategoriBelumDipilih = false;
  bool _sedangMenyimpan = false;

  bool get _modeUbah => widget.laporanAwal != null;

  @override
  void initState() {
    super.initState();
    final awal = widget.laporanAwal;
    _kontrolerNamaBarang = TextEditingController(text: awal?.namaBarang ?? '');
    _kontrolerDeskripsi = TextEditingController(text: awal?.deskripsi ?? '');
    _kontrolerNamaPelapor =
        TextEditingController(text: awal?.namaPelapor ?? '');
    _kontrolerKontak = TextEditingController(text: awal?.kontak ?? '');
    _kategoriTerpilih = awal?.kategori;
    _lokasiTerpilih = awal?.lokasi;
    _tanggal = awal?.tanggal ?? DateTime.now();
    _kontrolerTanggal =
        TextEditingController(text: formatTanggalIndonesia(_tanggal));
  }

  @override
  void dispose() {
    _kontrolerNamaBarang.dispose();
    _kontrolerDeskripsi.dispose();
    _kontrolerNamaPelapor.dispose();
    _kontrolerKontak.dispose();
    _kontrolerTanggal.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final hasil = await showDatePicker(
      context: context,
      initialDate: _tanggal,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      helpText: 'Pilih tanggal kejadian',
      cancelText: 'Batal',
      confirmText: 'Pilih',
    );
    if (hasil != null) {
      setState(() {
        _tanggal = hasil;
        _kontrolerTanggal.text = formatTanggalIndonesia(hasil);
      });
    }
  }

  Future<void> _simpan() async {
    // Kategori dipilih lewat grid custom, jadi validasinya manual
    // di luar validator TextFormField.
    setState(() => _kategoriBelumDipilih = _kategoriTerpilih == null);

    final formValid = _kunciForm.currentState!.validate();
    if (!formValid || _kategoriBelumDipilih) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Periksa lagi isian yang ditandai merah ya'),
        ),
      );
      return;
    }

    setState(() => _sedangMenyimpan = true);

    final provider = context.read<LaporanProvider>();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final laporan = LaporanBarang(
      id: widget.laporanAwal?.id,
      namaBarang: _kontrolerNamaBarang.text.trim(),
      kategori: _kategoriTerpilih!,
      // Mode ubah mempertahankan status lama; status hanya berubah
      // lewat halaman detail.
      status: _modeUbah ? widget.laporanAwal!.status : _jenisLaporan,
      lokasi: _lokasiTerpilih!,
      tanggal: _tanggal,
      deskripsi: _kontrolerDeskripsi.text.trim(),
      namaPelapor: _kontrolerNamaPelapor.text.trim(),
      kontak: _kontrolerKontak.text.trim(),
    );

    final berhasil =
        _modeUbah ? await provider.ubah(laporan) : await provider.tambah(laporan);

    if (!mounted) {
      return;
    }
    setState(() => _sedangMenyimpan = false);

    if (berhasil) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            _modeUbah
                ? 'Laporan berhasil diperbarui'
                : 'Laporan berhasil diterbitkan',
          ),
        ),
      );
    } else {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan, coba lagi ya')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_modeUbah ? 'Ubah Laporan' : 'Lapor Barang'),
      ),
      body: Form(
        key: _kunciForm,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            _modeUbah ? _infoStatusSaatIni() : _pilihanJenis(),
            const SizedBox(height: 24),
            _labelField('Nama Barang'),
            TextFormField(
              controller: _kontrolerNamaBarang,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Contoh: Dompet Kulit Cokelat',
                prefixIcon: Icon(Icons.inventory_2_rounded),
              ),
              validator: (nilai) {
                final teks = nilai?.trim() ?? '';
                if (teks.isEmpty) {
                  return 'Nama barang wajib diisi';
                }
                if (teks.length < 3) {
                  return 'Nama barang minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _labelField('Kategori'),
            _gridKategori(),
            if (_kategoriBelumDipilih) ...[
              const SizedBox(height: 8),
              const Text(
                'Pilih salah satu kategori barang',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFDC2626),
                ),
              ),
            ],
            const SizedBox(height: 20),
            _labelField('Lokasi'),
            DropdownButtonFormField<String>(
              initialValue: _lokasiTerpilih,
              isExpanded: true,
              decoration: const InputDecoration(
                hintText: 'Pilih lokasi kampus',
                prefixIcon: Icon(Icons.location_on_rounded),
              ),
              items: [
                for (final lokasi in daftarLokasiKampus)
                  DropdownMenuItem(value: lokasi, child: Text(lokasi)),
              ],
              onChanged: (nilai) => setState(() => _lokasiTerpilih = nilai),
              validator: (nilai) =>
                  nilai == null ? 'Lokasi wajib dipilih' : null,
            ),
            const SizedBox(height: 20),
            _labelField('Tanggal Kejadian'),
            TextFormField(
              controller: _kontrolerTanggal,
              readOnly: true,
              onTap: _pilihTanggal,
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.calendar_month_rounded),
                suffixIcon: Icon(Icons.arrow_drop_down_rounded),
              ),
            ),
            const SizedBox(height: 20),
            _labelField('Ciri-ciri Barang'),
            TextFormField(
              controller: _kontrolerDeskripsi,
              textCapitalization: TextCapitalization.sentences,
              minLines: 4,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText:
                    'Jelaskan warna, merek, isi, atau tanda khusus '
                    'yang membantu pemilik mengenali barangnya...',
                alignLabelWithHint: true,
              ),
              validator: (nilai) {
                final teks = nilai?.trim() ?? '';
                if (teks.isEmpty) {
                  return 'Ciri-ciri barang wajib diisi';
                }
                if (teks.length < 10) {
                  return 'Ciri-ciri minimal 10 karakter agar jelas';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _labelField('Nama Pelapor'),
            TextFormField(
              controller: _kontrolerNamaPelapor,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Nama kamu',
                prefixIcon: Icon(Icons.person_rounded),
              ),
              validator: (nilai) {
                final teks = nilai?.trim() ?? '';
                if (teks.isEmpty) {
                  return 'Nama pelapor wajib diisi';
                }
                if (teks.length < 3) {
                  return 'Nama minimal 3 karakter';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _labelField('Kontak WhatsApp'),
            TextFormField(
              controller: _kontrolerKontak,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                hintText: 'Contoh: 081234567890',
                prefixIcon: Icon(Icons.phone_rounded),
              ),
              validator: (nilai) {
                final teks = nilai?.trim() ?? '';
                if (teks.isEmpty) {
                  return 'Kontak wajib diisi';
                }
                final hanyaAngka = RegExp(r'^\+?[0-9]+$').hasMatch(teks);
                if (!hanyaAngka) {
                  return 'Kontak hanya boleh berisi angka';
                }
                final jumlahDigit = teks.replaceAll('+', '').length;
                if (jumlahDigit < 10) {
                  return 'Nomor kontak minimal 10 digit';
                }
                return null;
              },
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _sedangMenyimpan ? null : _simpan,
                icon: _sedangMenyimpan
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send_rounded),
                label: Text(
                  _sedangMenyimpan
                      ? 'Menyimpan...'
                      : (_modeUbah ? 'Simpan Perubahan' : 'Terbitkan Laporan'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Label di atas setiap field form.
  Widget _labelField(String teks) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        teks,
        style: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w800,
          color: AppTheme.warnaTeks,
        ),
      ),
    );
  }

  /// Dua kartu pilihan besar: "Saya Kehilangan" atau "Saya Menemukan".
  Widget _pilihanJenis() {
    return Row(
      children: [
        Expanded(
          child: _kartuJenis(
            status: StatusBarang.hilang,
            judul: 'Saya Kehilangan',
            keterangan: 'Barang saya hilang',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _kartuJenis(
            status: StatusBarang.ditemukan,
            judul: 'Saya Menemukan',
            keterangan: 'Saya menemukan barang',
          ),
        ),
      ],
    );
  }

  Widget _kartuJenis({
    required StatusBarang status,
    required String judul,
    required String keterangan,
  }) {
    final terpilih = _jenisLaporan == status;

    return GestureDetector(
      onTap: () => setState(() => _jenisLaporan = status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: terpilih
              ? status.warna.withValues(alpha: 0.1)
              : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: terpilih ? status.warna : AppTheme.warnaBorder,
            width: terpilih ? 1.8 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const SizedBox(height: 12),
            Text(
              judul,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppTheme.warnaTeks,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              keterangan,
              style: const TextStyle(
                fontSize: 12.5,
                color: AppTheme.warnaTeksRedup,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Info status saat ini pada mode ubah (tidak bisa diubah dari form).
  Widget _infoStatusSaatIni() {
    final status = widget.laporanAwal!.status;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: status.warna.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: status.warna.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Status saat ini',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.warnaTeksRedup,
                  ),
                ),
                const SizedBox(height: 6),
                BadgeStatus(status: status),
              ],
            ),
          ),
          const Expanded(
            child: Text(
              'Status diubah dari halaman detail laporan.',
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.45,
                color: AppTheme.warnaTeksRedup,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Grid pilihan kategori 4 kolom dengan ikon dan label.
  Widget _gridKategori() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: KategoriBarang.values.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemBuilder: (context, indeks) {
        final kategori = KategoriBarang.values[indeks];
        final terpilih = _kategoriTerpilih == kategori;

        return GestureDetector(
          onTap: () {
            setState(() {
              _kategoriTerpilih = kategori;
              _kategoriBelumDipilih = false;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            decoration: BoxDecoration(
              color: terpilih
                  ? kategori.warna.withValues(alpha: 0.13)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: terpilih ? kategori.warna : AppTheme.warnaBorder,
                width: terpilih ? 1.8 : 1,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  kategori.ikon,
                  size: 26,
                  color: terpilih
                      ? kategori.warna
                      : AppTheme.warnaTeksRedup,
                ),
                const SizedBox(height: 7),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    kategori.labelSingkat,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight:
                          terpilih ? FontWeight.w800 : FontWeight.w600,
                      color: terpilih
                          ? AppTheme.warnaTeks
                          : AppTheme.warnaTeksRedup,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
