// LAYER: View (halaman).
// Fungsi file: Riwayat transaksi per hari beserta subtotal (US-04).
// Edit membuka form berisi data lama, Hapus meminta konfirmasi dulu.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/format.dart';
import '../../viewmodel/filter_riwayat_viewmodel.dart';
import '../widgets/filter_riwayat.dart';
import '../../shared/warna.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../widgets/pilih_favorit.dart';
import '../widgets/item_transaksi.dart';
import '../widgets/latar_gradien.dart';

import 'form_pengeluaran_page.dart';

class RiwayatPage extends StatelessWidget {
  const RiwayatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LatarGradien(
      // Consumer: Riwayat otomatis diperbarui setelah tambah, edit, atau hapus (US-04 AC-07)
      child: ChangeNotifierProvider(
        create: (_) => FilterRiwayatViewModel(),
        child: Consumer<PengeluaranViewModel>(
          builder: (context, vm, _) {
            final filter = context.watch<FilterRiwayatViewModel>();
            final grup = filter.saring(
              vm.riwayatPerHari,
            ); // sudah dikelompokkan dan diurutkan oleh ViewModel

            // Tampilan kosong: pesan dan akses Tambah Pengeluaran (US-04 AC-10)
            if (grup.isEmpty && !filter.aktif) {
              return Column(
                children: [
                  Expanded(
                    child: Center(
                      child: SingleChildScrollView(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(32, 24, 32, 16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.account_balance_wallet_rounded,
                                size: 72,
                                color: Warna.hijauUtama,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Belum ada pengeluaran',
                                style: TextStyle(
                                  color: Warna.teks,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 8),
                              const Text(
                                'Ketuk + Catat di bawah untuk mulai.',
                                style: TextStyle(color: Warna.teksRedup),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
              children: [
                const Text(
                  'Riwayat Pengeluaran',
                  style: TextStyle(
                    color: Warna.teks,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Wrap(
                  spacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => bukaFilter(context, filter),
                      icon: const Icon(Icons.tune),
                      label: const Text('Filter'),
                    ),
                    if (filter.aktif)
                      TextButton(
                        onPressed: filter.reset,
                        child: const Text('Hapus semua filter'),
                      ),
                  ],
                ),
                if (filter.aktif)
                  Text(
                    [
                      if (filter.kategori != null) filter.kategori!.nama,
                      if (filter.awal != null)
                        '${tanggalPendek(filter.awal!)} – ${tanggalPendek(filter.akhir!)}',
                    ].join(' · '),
                    style: const TextStyle(
                      color: Warna.hijauUtama,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                if (grup.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Tidak ada transaksi yang sesuai. Coba ubah kategori atau tanggal.',
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 16),
                // Satu kartu per hari, berisi subtotal dan daftar transaksi hari itu
                for (final g in grup)
                  Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Warna.panel,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .8),
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                labelHari(g.tanggal),
                                style: const TextStyle(
                                  color: Warna.teksRedup,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Text(
                              'Total: ${rupiah(g.total)}',
                              style: const TextStyle(
                                color: Warna.teksRedup,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                        for (final p in g.items)
                          ItemTransaksi(
                            pengeluaran: p,
                            // Edit: buka form dengan data lama
                            onFavorit: () => simpanFavorit(context, p),
                            onEdit: () => bukaFormPengeluaran(context, awal: p),
                            // Hapus: dijalankan hanya setelah pengguna mengonfirmasi di dialog
                            onHapus: () async {
                              try {
                                await vm.hapus(p.id!);
                              } catch (_) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Transaksi belum terhapus. Coba lagi.',
                                      ),
                                    ),
                                  );
                                }
                              }
                            },
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
