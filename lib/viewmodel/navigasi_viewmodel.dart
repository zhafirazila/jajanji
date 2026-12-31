// LAYER: ViewModel.
// Fungsi file: menyimpan tab bawah yang sedang aktif.
import 'package:flutter/foundation.dart';

/// Tab: 0 Beranda, 1 Riwayat, 2 Rekap, 3 Pengaturan. Catat membuka rute terpisah.
/// Sengaja dijadikan ViewModel (bukan state lokal di MainShell) supaya halaman lain,
/// misalnya layar Sukses, bisa memindahkan tab langsung tanpa callback berantai.
class NavigasiViewModel extends ChangeNotifier {
  int _tab = 0;
  int get tab => _tab;

  /// Pindah tab. Kalau tab yang sama dipilih lagi, tidak ada yang perlu dibangun ulang.
  void pilih(int index) {
    if (index == _tab) return;
    _tab = index;
    notifyListeners();
  }
}
