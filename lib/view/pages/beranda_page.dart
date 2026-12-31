import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import '../../shared/status.dart';
import '../../viewmodel/navigasi_viewmodel.dart';
import '../../viewmodel/pengeluaran_viewmodel.dart';
import '../widgets/soft_glass.dart';
import '../widgets/aksi_transaksi.dart';
import '../widgets/pilih_favorit.dart';
import 'form_pengeluaran_page.dart';
import '../../viewmodel/profil_viewmodel.dart';

/// US-06: hanya mengubah View, data tetap berasal dari ViewModel.
class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});
  @override
  Widget build(BuildContext context) {
    final nav = context.read<NavigasiViewModel>();
    return GlassBackground(
      child: SafeArea(
        bottom: false,
        child: Consumer<PengeluaranViewModel>(
          builder: (context, vm, _) {
            final now = DateTime.now();
            final count = vm.items
                .where(
                  (p) =>
                      p.tanggal.year == now.year &&
                      p.tanggal.month == now.month,
                )
                .length;
            final loading =
                vm.status == Status.loading || vm.status == Status.notStarted;
            final failed = vm.status == Status.error;
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
              children: [
                const Text(
                  'jajanji.',
                  style: TextStyle(
                    fontSize: 34,
                    height: 1.1,
                    letterSpacing: -1.6,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFE4FACD),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  context.watch<ProfilViewModel>().sapaan,
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Yuk, catat pengeluaran hari ini!',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
                const SizedBox(height: 22),
                GlassSurface(
                  dark: true,
                  blur: true,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Total Pengeluaran Bulan Ini',
                        style: TextStyle(color: Colors.white, fontSize: 14),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                loading || failed
                                    ? '—'
                                    : rupiah(vm.totalBulanIni),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 34,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -1,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.bar_chart_rounded,
                            color: SoftGlass.lime,
                            size: 42,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            '${namaBulanPanjang[now.month - 1]} ${now.year}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          ),
                          if (!loading && !failed)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: .16),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                '$count transaksi',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Terakhir Dicatat',
                        style: TextStyle(
                          color: SoftGlass.ink,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => nav.pilih(1),
                      style: TextButton.styleFrom(
                        foregroundColor: SoftGlass.emerald,
                      ),
                      child: const Text('Lihat semua ›'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (loading)
                  const Center(
                    child: CircularProgressIndicator(color: SoftGlass.emerald),
                  )
                else if (failed)
                  GlassSurface(
                    child: Column(
                      children: [
                        const Text(
                          'Pengeluaran belum dapat dimuat.',
                          style: TextStyle(color: SoftGlass.ink),
                        ),
                        TextButton(
                          onPressed: () => vm.muat(),
                          child: const Text('Coba lagi'),
                        ),
                      ],
                    ),
                  )
                else if (vm.terakhirDicatat.isEmpty)
                  const GlassSurface(
                    child: Column(
                      children: [
                        Icon(
                          Icons.receipt_long_rounded,
                          color: SoftGlass.green,
                          size: 36,
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Belum ada pengeluaran.\nMulai catat pengeluaran pertamamu, yuk!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: SoftGlass.ink, height: 1.5),
                        ),
                      ],
                    ),
                  )
                else
                  ...vm.terakhirDicatat.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 9),
                      child: Semantics(
                        button: true,
                        hint: 'Buka detail pengeluaran',
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: ValueKey('terakhir-${p.id}'),
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => bukaAksi(
                              context,
                              p,
                              edit: () => bukaFormPengeluaran(context, awal: p),
                              favorit: () => simpanFavorit(context, p),
                              hapus: () async {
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
                            child: _RecentTransaction(p: p),
                          ),
                        ),
                      ),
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

class _RecentTransaction extends StatelessWidget {
  final Pengeluaran p;
  const _RecentTransaction({required this.p});
  @override
  Widget build(BuildContext context) {
    final color = p.kategori.warna;
    final metode = p.tunai ? 'Tunai' : 'Digital';
    return GlassSurface(
      radius: 20,
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Color.alphaBlend(
                color.withValues(alpha: .22),
                Colors.white,
              ),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              p.kategori.ikon,
              color: Color.lerp(color, Colors.black, .27),
              size: 24,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.kategori.nama,
                  style: const TextStyle(
                    color: SoftGlass.ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$metode · ${tanggalPendek(p.tanggal)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: SoftGlass.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                rupiah(p.nominal),
                textAlign: TextAlign.end,
                style: const TextStyle(
                  color: SoftGlass.ink,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            size: 18,
            color: SoftGlass.muted,
          ),
        ],
      ),
    );
  }
}
