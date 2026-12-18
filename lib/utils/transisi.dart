import 'package:flutter/material.dart';

// Transisi halaman custom LoFo.
//
// Navigasi bawaan Flutter terasa kaku; dua rute ini membuat
// perpindahan halaman terasa halus seperti aplikasi besar:
// halaman detail meluncur dari kanan, form muncul dari bawah
// (seolah membuka lembar baru). Keduanya digabung fade dan
// memakai kurva easeOutCubic (cepat di awal, melambat di akhir).

/// Rute geser dari kanan + fade, untuk halaman detail.
Route<T> ruteGeserKanan<T>(Widget halaman) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) => halaman,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final posisi = Tween<Offset>(
        begin: const Offset(0.08, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      final kejelasan = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      return SlideTransition(
        position: posisi,
        child: FadeTransition(opacity: kejelasan, child: child),
      );
    },
  );
}

/// Rute geser dari bawah + fade, untuk halaman form.
Route<T> ruteGeserBawah<T>(Widget halaman) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) => halaman,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final posisi = Tween<Offset>(
        begin: const Offset(0, 0.12),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      final kejelasan = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOut,
      );
      return SlideTransition(
        position: posisi,
        child: FadeTransition(opacity: kejelasan, child: child),
      );
    },
  );
}
