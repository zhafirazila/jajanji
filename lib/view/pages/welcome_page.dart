// LAYER: View (halaman).
// Fungsi file: layar sambutan untuk pengguna yang belum punya transaksi.
// Murni tampilan statis, jadi tidak membutuhkan ViewModel.
import 'package:flutter/material.dart';

import '../../shared/warna.dart';
import '../widgets/latar_gradien.dart';
import '../widgets/tombol_utama.dart';
import 'main_shell.dart';

class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradien(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const Spacer(), // pendorong ruang kosong supaya isi berada di tengah
              // Stack menumpuk widget: lingkaran cahaya di lapisan belakang, kotak ikon di depan
              Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 170,
                    height: 170,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Warna.hijauMuda.withValues(alpha: 0.12),
                    ),
                  ),
                  Container(
                    width: 110,
                    height: 110,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFFB6F28E), Warna.hijauUtama],
                      ),
                    ),
                    child: const Icon(Icons.account_balance_wallet_rounded,
                        size: 56, color: Warna.hijauGelap),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              const Text('jajanji.',
                  style: TextStyle(color: Colors.white, fontSize: 40, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              const Text('Jajan, lalu janji\nmencatat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              const Text(
                'Catat pengeluaran tunai maupun digital dengan cepat, sederhana, dan praktis.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white70, height: 1.4),
              ),
              const SizedBox(height: 28),
              // Tiga keunggulan aplikasi, disusun sejajar ke samping dengan Row
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _FiturKecil(ikon: Icons.touch_app_rounded, label: 'Mudah\ndigunakan'),
                  _FiturKecil(ikon: Icons.wifi_off_rounded, label: 'Bisa offline\n(tanpa internet)'),
                  _FiturKecil(ikon: Icons.phone_android_rounded, label: 'Data tersimpan\ndi perangkat'),
                ],
              ),
              const Spacer(),
              TombolUtama(
                label: 'Mulai Mencatat',
                // pushReplacement menggantikan halaman ini, jadi tombol kembali
                // di halaman utama tidak membawa pengguna lagi ke Welcome
                onTap: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const MainShell()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Ikon kecil dengan keterangan di bawahnya, dipakai untuk tiga keunggulan di Welcome.
class _FiturKecil extends StatelessWidget {
  final IconData ikon;
  final String label;
  const _FiturKecil({required this.ikon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Warna.hijauUtama.withValues(alpha: 0.35),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(ikon, color: Warna.hijauMuda),
        ),
        const SizedBox(height: 8),
        Text(label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}