import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../utils/transisi.dart';
import 'beranda_screen.dart';
import 'form_laporan_screen.dart';
import 'statistik_screen.dart';
import 'tentang_screen.dart';

/// Kerangka utama aplikasi: menampung tiga halaman tab dan
/// navigasi bawah model "floating pill".
///
/// Navigasinya dibuat custom (bukan NavigationBar bawaan) supaya
/// terasa seperti aplikasi perusahaan besar: wadah pill putih
/// melayang di atas tepi bawah layar, dan indikator gradien brand
/// bergeser halus mengikuti tab aktif dengan [AnimatedPositioned].
/// Ikon tab aktif membesar sedikit dan labelnya menebal.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _indeksTab = 0;

  static const List<Widget> _halaman = [
    BerandaScreen(),
    StatistikScreen(),
    TentangScreen(),
  ];

  static const List<IconData> _ikonTab = [
    Icons.home_rounded,
    Icons.bar_chart_rounded,
    Icons.info_rounded,
  ];

  static const List<String> _labelTab = [
    'Beranda',
    'Statistik',
    'Tentang',
  ];

  void _pindahTab(int indeks) {
    if (indeks == _indeksTab) {
      return;
    }
    setState(() => _indeksTab = indeks);
  }

  void _bukaFormLaporan() {
    Navigator.of(context).push(
      ruteGeserBawah(const FormLaporanScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Halaman aktif dengan transisi fade + geser halus.
          Positioned.fill(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) {
                final posisi = Tween<Offset>(
                  begin: const Offset(0.03, 0),
                  end: Offset.zero,
                ).animate(animation);
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(position: posisi, child: child),
                );
              },
              child: KeyedSubtree(
                key: ValueKey(_indeksTab),
                child: _halaman[_indeksTab],
              ),
            ),
          ),

          // Tombol "Lapor Barang", hanya tampil di tab Beranda dan
          // muncul/hilang dengan animasi membesar-mengecil.
          Positioned(
            right: 20,
            bottom: 104,
            child: IgnorePointer(
              ignoring: _indeksTab != 0,
              child: AnimatedOpacity(
                opacity: _indeksTab == 0 ? 1 : 0,
                duration: const Duration(milliseconds: 250),
                child: AnimatedScale(
                  scale: _indeksTab == 0 ? 1 : 0.6,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOutBack,
                  child: FloatingActionButton.extended(
                    onPressed: _bukaFormLaporan,
                    backgroundColor: AppTheme.warnaSekunder,
                    foregroundColor: Colors.white,
                    elevation: 6,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    icon: const Icon(Icons.add_rounded),
                    label: const Text(
                      'Lapor Barang',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Navigasi floating pill.
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: _navigasiPill(),
          ),
        ],
      ),
    );
  }

  /// Wadah navigasi pill melayang beserta indikator gesernya.
  Widget _navigasiPill() {
    return Container(
      height: 68,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.warnaBorder),
        boxShadow: [
          BoxShadow(
            color: AppTheme.warnaPrimer.withValues(alpha: 0.14),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          // Lebar satu item tab: lebar wadah dikurangi padding
          // kiri-kanan 8, lalu dibagi tiga tab.
          final lebarItem = (constraints.maxWidth - 16) / 3;

          return Stack(
            children: [
              // Indikator pill gradien yang bergeser ke tab aktif.
              AnimatedPositioned(
                duration: const Duration(milliseconds: 350),
                curve: Curves.easeOutCubic,
                left: 8 + _indeksTab * lebarItem,
                top: 8,
                bottom: 8,
                width: lebarItem,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: AppTheme.gradienBrand,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
              Row(
                children: [
                  for (int i = 0; i < _labelTab.length; i++)
                    Expanded(child: _itemTab(i)),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  /// Satu item tab: ikon yang membesar saat aktif + label.
  Widget _itemTab(int indeks) {
    final aktif = indeks == _indeksTab;
    final warna = aktif ? Colors.white : const Color(0xFF8A9A96);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _pindahTab(indeks),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AnimatedScale(
            scale: aktif ? 1.15 : 1,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOutBack,
            child: TweenAnimationBuilder<Color?>(
              tween: ColorTween(begin: warna, end: warna),
              duration: const Duration(milliseconds: 250),
              builder: (context, warnaAnimasi, child) {
                return Icon(
                  _ikonTab[indeks],
                  size: 24,
                  color: warnaAnimasi,
                );
              },
            ),
          ),
          const SizedBox(height: 3),
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 250),
            style: GoogleFonts.plusJakartaSans(
              fontSize: 11,
              fontWeight: aktif ? FontWeight.w800 : FontWeight.w500,
              color: warna,
            ),
            child: Text(_labelTab[indeks]),
          ),
        ],
      ),
    );
  }
}
