// LAYER: View (halaman).
// Fungsi file: halaman Beranda (US-06). Menampilkan total bulan ini, tombol Tambah
// Pengeluaran, jalan pintas ke Riwayat dan Rekap, serta lima transaksi terakhir dicatat.
// Semua angka dihitung ViewModel; halaman ini hanya menampilkan.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/format.dart';
import '../../shared/warna.dart';
import '../../viewmodel/navigasi_viewmodel.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../widgets/item_transaksi.dart';
import '../widgets/latar_gradien.dart';
import '../widgets/tombol_utama.dart';
import 'form_pengeluaran_page.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context) {
    // read dipakai (bukan watch) karena kita hanya memanggil method pilih,
    // bukan menampilkan nilai tab, jadi halaman tidak perlu dibangun ulang
    final nav = context.read<NavigasiViewModel>();

    return LatarGradien(
      // Consumer: setiap data transaksi berubah, bagian ini otomatis digambar ulang (US-06 AC-06)
      child: Consumer<PengeluaranViewModel>(
        builder: (context, vm, _) {
          final terakhir = vm.terakhirDicatat;
          // ListView dipakai (bukan Column) agar halaman bisa di-scroll dan tidak overflow
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              // Sapaan
              const Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Warna.hijauMuda,
                    child: Icon(Icons.person_rounded, color: Warna.hijauGelap),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text('Halo, Zhafira! 👋',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Total pengeluaran bulan berjalan
              const Text('Total Pengeluaran Bulan Ini',
                  style: TextStyle(color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 4),
              Text(rupiah(vm.totalBulanIni),
                  style: const TextStyle(color: Colors.white, fontSize: 34, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),

              // Tombol utama yang jelas terlihat (US-06 AC-04)
              TombolUtama(
                label: 'Tambah Pengeluaran',
                onTap: () => bukaFormPengeluaran(context),
              ),
              const SizedBox(height: 14),

              // Jalan pintas ke Riwayat dan Rekap (US-06 AC-05)
              Row(
                children: [
                  Expanded(
                    child: _AksiCepat(
                      ikon: Icons.history_rounded,
                      label: 'Riwayat',
                      onTap: () => nav.pilih(1),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AksiCepat(
                      ikon: Icons.bar_chart_rounded,
                      label: 'Rekap',
                      onTap: () => nav.pilih(2),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Panel "Terakhir Dicatat"
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Warna.panel,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text('Terakhir Dicatat',
                              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 16)),
                        ),
                        GestureDetector(
                          onTap: () => nav.pilih(1),
                          child: const Text('Lihat Semua >',
                              style: TextStyle(color: Warna.hijauMuda, fontSize: 12)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Tampilan kosong kalau belum ada transaksi (US-06 AC-07)
                    if (terakhir.isEmpty)
                      const Padding(
                        padding: EdgeInsets.all(16),
                        child: Text(
                          'Belum ada pengeluaran.\nMulai catat pengeluaran pertamamu, yuk!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white70, height: 1.4),
                        ),
                      )
                    else
                    // Tanda ... (spread) memasukkan setiap item hasil map ke dalam children
                      ...terakhir.map((p) => ItemTransaksi(pengeluaran: p, minus: true)),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Tombol jalan pintas (ikon dan label) di bawah tombol Tambah Pengeluaran.
class _AksiCepat extends StatelessWidget {
  final IconData ikon;
  final String label;
  final VoidCallback onTap;
  const _AksiCepat({required this.ikon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Warna.kartu,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(ikon, color: Warna.hijauUtama),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w700, color: Warna.teks)),
          ],
        ),
      ),
    );
  }
}