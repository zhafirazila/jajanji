// LAYER: View (widget yang dipakai ulang).
// Fungsi file: tombol hijau bergradien yang dipakai di seluruh aplikasi.
import 'package:flutter/material.dart';

class TombolUtama extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const TombolUtama({super.key, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    // Container memberi gradien dan sudut tumpul
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFDDF9B4), Color(0xFFC9F58F)],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      // Material transparan + InkWell dipakai agar efek percikan saat ditekan
      // tetap terlihat di atas gradien
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 15),
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  color: Color(0xFF075B48),
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
