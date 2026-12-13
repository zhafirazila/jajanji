// LAYER: View (halaman).
// Fungsi file: umpan balik keberhasilan setelah transaksi baru disimpan (bagian dari US-01).
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import '../../shared/warna.dart';
import '../../viewmodel/navigasi_viewmodel.dart';
import '../widgets/latar_gradien.dart';
import '../widgets/tombol_utama.dart';
import 'form_pengeluaran_page.dart';

class SuksesPage extends StatelessWidget {
  /// Transaksi yang baru disimpan, hanya untuk ditampilkan ringkasannya.
  final Pengeluaran data;
  const SuksesPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradien(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Ikon centang besar
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: Warna.hijauUtama,
                    borderRadius: BorderRadius.circular(26),
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: Colors.white,
                    size: 60,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Pengeluaran\nberhasil dicatat!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Warna.teks,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 24),

                // Ringkasan transaksi yang baru disimpan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Warna.panel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        data.kategori.ikon,
                        color: data.kategori.warna,
                        size: 30,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        data.kategori.nama,
                        style: const TextStyle(
                          color: Warna.teks,
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${rupiah(data.nominal)} · ${data.tunai ? 'Tunai' : 'Digital'}',
                        style: const TextStyle(color: Warna.teksRedup),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Lihat Riwayat: ganti ke tab Riwayat, lalu tutup semua halaman
                // di atas halaman utama (popUntil isFirst kembali ke halaman paling awal)
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Warna.teks,
                      side: const BorderSide(color: Colors.black26),
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      context.read<NavigasiViewModel>().pilih(1);
                      Navigator.popUntil(context, (r) => r.isFirst);
                    },
                    child: const Text('Lihat Riwayat'),
                  ),
                ),
                const SizedBox(height: 12),
                // Tambah Lagi: membuka form kosong, menggantikan layar Sukses ini
                TombolUtama(
                  label: 'Tambah Lagi',
                  onTap: () => bukaFormPengeluaran(context, ganti: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
