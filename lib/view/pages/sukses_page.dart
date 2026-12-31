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

class SuksesPage extends StatefulWidget {
  /// Transaksi yang baru disimpan, hanya untuk ditampilkan ringkasannya.
  final Pengeluaran data;
  final Future<void> Function(BuildContext)? setelahSimpan;
  const SuksesPage({super.key, required this.data, this.setelahSimpan});
  @override
  State<SuksesPage> createState() => _SuksesState();
}

class _SuksesState extends State<SuksesPage> {
  Pengeluaran get data => widget.data;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        widget.setelahSimpan?.call(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: LatarGradien(
        child: Column(
          children: [
            Expanded(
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
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                rupiah(data.nominal),
                                style: const TextStyle(
                                  color: Warna.teks,
                                  fontSize: 40,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  data.kategori.ikon,
                                  color: data.kategori.warna,
                                  size: 23,
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    "${data.kategori.nama} · ${data.tunai ? 'Tunai' : 'Digital'}",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Warna.teksRedup,
                                      fontSize: 16,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
            ),
            TombolUtama(
              label: 'Catat lagi',
              ikon: Icons.add_rounded,
              onTap: () => bukaFormPengeluaran(context, ganti: true),
              alternatif: 'Kembali ke Beranda',
              onAlternatif: () {
                context.read<NavigasiViewModel>().pilih(0);
                Navigator.popUntil(context, (r) => r.isFirst);
              },
            ),
          ],
        ),
      ),
    );
  }
}
