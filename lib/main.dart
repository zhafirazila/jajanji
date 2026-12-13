// LAYER: Titik masuk aplikasi.
// Fungsi file: memilih sumber data, mendaftarkan semua ViewModel lewat MultiProvider,
// lalu menjalankan aplikasi. Di sinilah tiga lapisan MVVM "disambungkan".
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'repository/pengeluaran_repository.dart';
import 'shared/warna.dart';
import 'view/pages/gerbang_awal.dart';
import 'viewmodel/navigasi_viewmodel.dart';
import 'viewmodel/pengeluaran_viewmodel.dart';
import 'viewmodel/rekap_viewmodel.dart';

/// Fungsi pertama yang dijalankan.
/// Repository dipilih di sini: SQLite di perangkat Android, atau memori saat pratinjau
/// di Chrome (kIsWeb bernilai true di web, dan sqflite tidak mendukung web).
void main() {
  // Diperlukan karena kita memakai plugin (sqflite) sebelum runApp dipanggil
  WidgetsFlutterBinding.ensureInitialized();
  final PengeluaranRepository repo = kIsWeb
      ? PengeluaranRepositoryMemori()
      : PengeluaranRepositorySqlite();
  runApp(JajanjiApp(repository: repo));
}

/// Widget akar aplikasi.
class JajanjiApp extends StatelessWidget {
  /// Repository yang akan disuntikkan ke ViewModel (dependency injection sederhana).
  final PengeluaranRepository repository;
  const JajanjiApp({super.key, required this.repository});

  @override
  Widget build(BuildContext context) {
    // MultiProvider mendaftarkan semua ViewModel di akar aplikasi, sehingga
    // halaman mana pun bisa membacanya lewat Consumer atau context.read.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          lazy: false, // dibuat langsung saat aplikasi mulai, tidak menunggu ada yang memintanya
          create: (_) => PengeluaranViewModel(repository)
            ..muat(), // .. memanggil muat() setelah objek dibuat
        ),
        ChangeNotifierProvider(create: (_) => NavigasiViewModel()),
        ChangeNotifierProvider(create: (_) => RekapViewModel()),
      ],
      child: MaterialApp(
        title: 'Jajanji',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: Warna.hijauUtama,
          scaffoldBackgroundColor: Warna.kartu,
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white.withValues(alpha: .8),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFFBCD6C7)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Warna.hijauUtama, width: 2),
            ),
          ),
        ),
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: const SystemUiOverlayStyle(
            statusBarColor: Color(0xFF075B48),
            statusBarIconBrightness: Brightness.light,
            statusBarBrightness: Brightness.dark,
            systemNavigationBarColor: Color(0xFFEDF5EB),
            systemNavigationBarIconBrightness: Brightness.dark,
          ),
          child: child!,
        ),
        home: const GerbangAwal(),
      ),
    );
  }
}
