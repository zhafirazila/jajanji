// LAYER: Shared (pendukung yang dipakai semua lapisan).
// Fungsi file: menyimpan warna tema Jajanji di satu tempat supaya semua halaman
// memakai warna yang sama dan gampang diganti.
import 'package:flutter/material.dart';

/// Kumpulan warna dan gradien tema Jajanji (hijau gelap).
/// Kalau mau mengganti tema, cukup ubah file ini dan semua halaman ikut berubah.
class Warna {
  // Warna dasar hijau, dari yang paling gelap sampai yang paling terang
  static const hijauGelap = Color(0xFF0A2E20);
  static const hijauTua = Color(0xFF0F4A33);
  static const hijauUtama = Color(0xFF358D69);
  static const hijauMuda = Color(0xFFC9F58F);

  // Warna untuk kartu putih, teks, dan peringatan
  static const kartu = Color(0xFFF5FAF5);
  static const teks = Color(0xFF153B2C);
  static const teksRedup = Color(0xFF50685E);
  static const merah = Color(
    0xFFE5484D,
  ); // dipakai untuk aksi hapus dan pesan error

  /// Gradien latar halaman: hijau tua di atas, hijau gelap di bawah.
  static const latar = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [hijauTua, hijauGelap],
  );

  /// Putih transparan untuk panel di atas latar gelap.
  /// Memakai getter (bukan const) karena withValues bukan konstanta.
  static Color get panel => Colors.white.withValues(alpha: 0.78);
}
