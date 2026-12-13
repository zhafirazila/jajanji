// LAYER: View (halaman).
// Fungsi file: Rekap bulanan (US-05). Pengguna memilih bulan dengan panah, lalu melihat
// total, pembagian Tunai/Digital, dan rincian per kategori. Semua dihitung RekapViewModel.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/format.dart';
import '../../shared/warna.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../../viewmodel/rekap_viewmodel.dart';
import '../widgets/latar_gradien.dart';

class RekapPage extends StatelessWidget {
  const RekapPage({super.key});

  @override
  Widget build(BuildContext context) {
    return LatarGradien(
      // Consumer2 mendengarkan dua ViewModel sekaligus: data transaksi dan bulan yang dipilih.
      // Rekap pun otomatis ter-update kalau transaksi berubah (US-05 AC-05).
      child: Consumer2<PengeluaranViewModel, RekapViewModel>(
        builder: (context, data, rekapVm, _) {
          final rekap = rekapVm.hitung(data.items);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 116),
            children: [
              const Text(
                'Rekap Pengeluaran',
                style: TextStyle(
                  color: Warna.teks,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),

              // Pemilih bulan: panah mati (abu-abu) di batas awal dan batas bulan ini
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: rekapVm.bisaMundur
                        ? rekapVm.bulanSebelumnya
                        : null,
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: Warna.teks,
                    disabledColor: Colors.black26,
                  ),
                  Text(
                    rekap.label,
                    style: const TextStyle(
                      color: Warna.teks,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  IconButton(
                    onPressed: rekapVm.bisaMaju
                        ? rekapVm.bulanBerikutnya
                        : null,
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: Warna.teks,
                    disabledColor: Colors.black26,
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Kartu total. Bulan tanpa transaksi otomatis menampilkan Rp0 (US-05 AC-06)
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Warna.panel,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Pengeluaran',
                      style: TextStyle(color: Warna.teksRedup, fontSize: 13),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rupiah(rekap.total),
                      style: const TextStyle(
                        color: Warna.teks,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              if (rekap.kosong)
                // Pesan untuk periode tanpa transaksi
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Warna.panel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                  child: const Text(
                    'Belum ada pengeluaran di bulan ini.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Warna.teksRedup),
                  ),
                )
              else ...[
                // Pembagian Tunai dan Digital, lengkap dengan persentase (US-05 AC-04)
                Row(
                  children: [
                    Expanded(
                      child: _KotakMetode(
                        judul: 'Tunai',
                        nilai: rekap.tunai,
                        persen: rekap.persen(rekap.tunai),
                        ikon: Icons.payments_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _KotakMetode(
                        judul: 'Digital',
                        nilai: rekap.digital,
                        persen: rekap.persen(rekap.digital),
                        ikon: Icons.qr_code_2_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Rincian per kategori: nominal, persentase, dan batang progres (US-05 AC-03)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Warna.panel,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Berdasarkan Kategori',
                        style: TextStyle(
                          color: Warna.teks,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final e in rekap.perKategori)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 7),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: e.key.warna.withValues(alpha: .18),
                                      borderRadius: BorderRadius.circular(11),
                                    ),
                                    child: Icon(
                                      e.key.ikon,
                                      color: Color.lerp(
                                        e.key.warna,
                                        Colors.black,
                                        .24,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      e.key.nama,
                                      style: const TextStyle(
                                        color: Warna.teks,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                    child: Text(
                                      rupiah(e.value),
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(
                                        color: Warna.teks,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: e.value / rekap.total,
                                        minHeight: 8,
                                        backgroundColor: Colors.black12,
                                        color: e.key.warna,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${rekap.persen(e.value)}%',
                                    style: const TextStyle(
                                      color: Warna.teksRedup,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

/// Kotak kecil berisi ikon, judul metode, persentase, dan nominalnya.
class _KotakMetode extends StatelessWidget {
  final String judul;
  final int nilai;
  final int persen;
  final IconData ikon;
  const _KotakMetode({
    required this.judul,
    required this.nilai,
    required this.persen,
    required this.ikon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Warna.panel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: .8)),
      ),
      child: Row(
        children: [
          Icon(ikon, color: Warna.hijauUtama),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$judul · $persen%',
                  style: const TextStyle(color: Warna.teksRedup, fontSize: 12),
                ),
                Text(
                  rupiah(nilai),
                  style: const TextStyle(
                    color: Warna.teks,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
