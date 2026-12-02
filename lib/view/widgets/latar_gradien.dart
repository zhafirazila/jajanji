// LAYER: View (widget yang dipakai ulang).
// Fungsi file: latar gradien hijau dan SafeArea yang dipakai hampir semua halaman,
// jadi tidak perlu menulis ulang dekorasi yang sama di setiap halaman.
import 'package:flutter/material.dart';

import '../../shared/warna.dart';

class LatarGradien extends StatelessWidget {
  final Widget child;
  const LatarGradien({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      // Memenuhi seluruh layar supaya gradien menutupi semua area
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(gradient: Warna.latar),
      // SafeArea menjaga isi tidak tertutup notch dan status bar
      child: SafeArea(child: child),
    );
  }
}