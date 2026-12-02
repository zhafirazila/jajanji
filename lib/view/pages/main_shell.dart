// LAYER: View (halaman).
// Fungsi file: kerangka utama aplikasi, yaitu navigasi bawah dan penentu halaman yang tampil.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/warna.dart';
import '../../viewmodel/navigasi_viewmodel.dart';
import 'beranda_page.dart';
import 'rekap_page.dart';
import 'riwayat_page.dart';

/// Halaman Pengaturan sengaja belum ada: menurut US-06 AC-05 halaman itu baru ditampilkan
/// setelah ada fitur yang membutuhkannya (pengingat US-07 atau kategori kustom US-11).
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  /// Urutan daftar ini harus sama dengan urutan item di BottomNavigationBar.
  static const _halaman = [BerandaPage(), RiwayatPage(), RekapPage()];

  @override
  Widget build(BuildContext context) {
    // Consumer membangun ulang kerangka ini setiap tab berpindah
    return Consumer<NavigasiViewModel>(
      builder: (context, nav, _) => Scaffold(
        body: _halaman[nav.tab],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: nav.tab,
          onTap: nav.pilih, // mengirim indeks tab yang ditekan ke ViewModel
          type: BottomNavigationBarType.fixed,
          backgroundColor: Warna.kartu,
          selectedItemColor: Warna.hijauUtama,
          unselectedItemColor: Warna.teksRedup,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_rounded), label: 'Beranda'),
            BottomNavigationBarItem(icon: Icon(Icons.receipt_long_rounded), label: 'Riwayat'),
            BottomNavigationBarItem(icon: Icon(Icons.bar_chart_rounded), label: 'Rekap'),
          ],
        ),
      ),
    );
  }
}