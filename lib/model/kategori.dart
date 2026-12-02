// LAYER: Model.
// Fungsi file: mendefinisikan tujuh kategori bawaan Jajanji (US-02 AC-01).
import 'package:flutter/material.dart';

/// Enum kategori pengeluaran. Memakai enhanced enum, artinya setiap kategori
/// membawa data sendiri: nama tampilan, ikon, dan warna.
/// Seluruhnya bersifat tetap sehingga tidak bisa diubah, dihapus, atau disembunyikan pengguna.
enum Kategori {
  makanan('Makanan', Icons.lunch_dining_rounded, Color(0xFFF59E0B)),
  jajan('Jajan', Icons.local_cafe_rounded, Color(0xFFEF4444)),
  transportasi('Transportasi', Icons.directions_bus_rounded, Color(0xFF0EA5E9)),
  belanja('Belanja', Icons.shopping_bag_rounded, Color(0xFFF97316)),
  hiburan('Hiburan', Icons.sports_esports_rounded, Color(0xFF8B5CF6)),
  tagihan('Tagihan', Icons.receipt_long_rounded, Color(0xFF6366F1)),
  lainnya('Lainnya', Icons.more_horiz_rounded, Color(0xFF64748B));

  final String nama;
  final IconData ikon;
  final Color warna;
  const Kategori(this.nama, this.ikon, this.warna);
}
