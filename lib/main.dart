import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/laporan_provider.dart';
import 'screens/main_shell.dart';
import 'theme/app_theme.dart';

/// Titik masuk aplikasi LoFo.
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const LoFoApp());
}

/// Widget akar aplikasi.
///
/// [MultiProvider] menyediakan [LaporanProvider] ke seluruh halaman,
/// dan data langsung dimuat dari database begitu aplikasi dibuka
/// (tanda `..muatData()`), jadi beranda tidak perlu menunggu
/// pengguna menekan apa pun.
class LoFoApp extends StatelessWidget {
  const LoFoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => LaporanProvider()..muatData(),
        ),
      ],
      child: MaterialApp(
        title: 'LoFo',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.terang,
        home: const MainShell(),
      ),
    );
  }
}
