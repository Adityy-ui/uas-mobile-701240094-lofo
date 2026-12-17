import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Pusat identitas visual LoFo.
///
/// Semua warna, gradien, dan gaya komponen didefinisikan di satu
/// tempat ini supaya tampilan konsisten di semua halaman dan mudah
/// diubah tanpa berburu kode di banyak file.
class AppTheme {
  AppTheme._();

  /// Teal dalam, warna utama brand LoFo.
  static const Color warnaPrimer = Color(0xFF0B5563);

  /// Emerald, warna pendukung brand (ujung gradien, aksen positif).
  static const Color warnaSekunder = Color(0xFF0E9F6E);

  /// Amber, aksen hangat yang dipakai secukupnya.
  static const Color warnaAksen = Color(0xFFF59E0B);

  /// Latar aplikasi: putih kehijauan sangat muda.
  static const Color warnaLatar = Color(0xFFF6F8F7);

  /// Garis tepi kartu dan input.
  static const Color warnaBorder = Color(0xFFE6ECEA);

  /// Warna teks utama (teal sangat gelap, lebih lembut dari hitam).
  static const Color warnaTeks = Color(0xFF12211F);

  /// Warna teks pendukung/penjelasan.
  static const Color warnaTeksRedup = Color(0xFF6B7C78);

  /// Gradien brand untuk header dan kartu utama:
  /// teal dalam mengalir ke emerald secara diagonal.
  static const LinearGradient gradienBrand = LinearGradient(
    colors: [
      Color(0xFF0B5563),
      Color(0xFF0C7A6D),
      Color(0xFF0E9F6E),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Dekorasi kartu standar LoFo: putih, sudut membulat,
  /// border tipis, dan bayangan sangat lembut.
  /// Dipakai semua kartu agar konsisten.
  static BoxDecoration dekorasiKartu({double radius = 20}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: warnaBorder),
      boxShadow: [
        BoxShadow(
          color: warnaPrimer.withValues(alpha: 0.05),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  /// Tema terang Material 3 untuk seluruh aplikasi.
  static ThemeData get terang {
    final skemaWarna = ColorScheme.fromSeed(
      seedColor: warnaPrimer,
      brightness: Brightness.light,
    ).copyWith(
      primary: warnaPrimer,
      secondary: warnaSekunder,
      surface: Colors.white,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: skemaWarna,
      scaffoldBackgroundColor: warnaLatar,
      // Plus Jakarta Sans: font karya anak bangsa yang modern
      // dan terbaca jelas di layar kecil.
      textTheme: GoogleFonts.plusJakartaSansTextTheme().apply(
        bodyColor: warnaTeks,
        displayColor: warnaTeks,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: warnaLatar,
        foregroundColor: warnaTeks,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 19,
          fontWeight: FontWeight.w800,
          color: warnaTeks,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          color: warnaTeksRedup,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: warnaBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: warnaBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: warnaPrimer, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFDC2626)),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.6),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: warnaPrimer,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: warnaTeks,
          backgroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          side: const BorderSide(color: warnaBorder),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: warnaTeks,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        contentTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      dividerColor: warnaBorder,
    );
  }
}
