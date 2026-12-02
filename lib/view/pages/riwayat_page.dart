// LAYER: View (halaman).
// Fungsi file: Riwayat transaksi per hari beserta subtotal (US-04).
// Edit membuka form berisi data lama, Hapus meminta konfirmasi dulu.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/format.dart';
import '../../shared/warna.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../widgets/item_transaksi.dart';
import '../widgets/latar_gradien.dart';
import '../widgets/tombol_utama.dart';
import 'form_pengeluaran_page.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LatarGradien(
      // Consumer: Riwayat otomatis diperbarui setelah tambah, edit, atau hapus (US-04 AC-07)
      child: Consumer<PengeluaranViewModel>(
        builder: (context, vm, _) {
          final grup = vm.riwayatPerHari; // sudah dikelompokkan dan diurutkan oleh ViewModel

          // Tampilan kosong: pesan dan akses Tambah Pengeluaran (US-04 AC-10)
          if (grup.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.account_balance_wallet_rounded, size: 72, color: Warna.hijauMuda),
                    const SizedBox(height: 16),
                    const Text('Belum ada pengeluaran',
                        style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    const Text('Mulai catat pengeluaran pertamamu, yuk!',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 24),
                    TombolUtama(
                      label: 'Tambah Pengeluaran',
                      onTap: () => bukaFormPengeluaran(context),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            children: [
              const Text('Riwayat Pengeluaran',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 16),
              // Satu kartu per hari, berisi subtotal dan daftar transaksi hari itu
              for (final g in grup)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Warna.panel,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(labelHari(g.tanggal),
                                style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ),
                          Text('Total: ${rupiah(g.total)}',
                              style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      ),
                      for (final p in g.items)
                        ItemTransaksi(
                          pengeluaran: p,
                          // Edit: buka form dengan data lama
                          onEdit: () => bukaFormPengeluaran(context, awal: p),
                          // Hapus: dijalankan hanya setelah pengguna mengonfirmasi di dialog
                          onHapus: () => vm.hapus(p.id!),
                        ),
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