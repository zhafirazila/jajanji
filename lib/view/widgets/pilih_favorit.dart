import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import '../../viewmodel/favorit_viewmodel.dart';
import 'soft_glass.dart';
import 'aksi_transaksi.dart';

Future<void> simpanFavorit(BuildContext context, Pengeluaran transaksi) async {
  final vm = context.read<FavoritViewModel>();
  final pesan = ScaffoldMessenger.of(context);
  String hasil;
  try {
    if (vm.gagalMuat) await vm.muat();
    final baru = await vm.tambah(transaksi);
    hasil = baru
        ? 'Favorit tersedia di Tambah Pengeluaran'
        : 'Sudah ada di favorit';
  } catch (_) {
    hasil = 'Belum bisa menyimpan favorit. Coba lagi.';
  }
  if (context.mounted) {
    pesan
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(hasil),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 105),
        ),
      );
  }
}

Future<void> _hapus(
  BuildContext context,
  FavoritViewModel vm,
  Pengeluaran p,
) async {
  try {
    await vm.hapus(p.id!);
  } catch (_) {
    if (context.mounted) {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Favorit belum terhapus'),
          content: const Text('Coba lagi nanti.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    }
  }
}

Future<Pengeluaran?> pilihFavorit(
  BuildContext context,
  ValueChanged<Pengeluaran> edit,
) {
  return showModalBottomSheet<Pengeluaran>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: SoftGlass.canvas,
    builder: (ctx) {
      final vm = ctx.watch<FavoritViewModel>();
      return SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(ctx).height * .74,
          ),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(18, 14, 18, 24),
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Favorit saya',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 21,
                        color: SoftGlass.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup',
                    onPressed: () => Navigator.pop(ctx),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              if (vm.sibuk) const LinearProgressIndicator(),
              if (vm.gagalMuat)
                TextButton(
                  onPressed: vm.muat,
                  child: const Text('Gagal memuat. Coba lagi'),
                )
              else if (vm.items.isEmpty && !vm.sibuk)
                const Text(
                  'Buka Riwayat, ketuk ⋮ pada transaksi, lalu pilih “Simpan sebagai favorit”.',
                )
              else if (vm.items.isNotEmpty) ...[
                const Text(
                  'Pilih untuk mengisi formulir dengan tanggal hari ini. Kamu masih bisa mengubahnya sebelum menyimpan.',
                ),
                const SizedBox(height: 14),
                for (final p in vm.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassSurface(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      child: ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: Icon(p.kategori.ikon, color: p.kategori.warna),
                        title: Text(
                          rupiah(p.nominal),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: SoftGlass.emerald,
                          ),
                        ),
                        subtitle: Text(
                          [
                            p.kategori.nama,
                            p.tunai ? 'Tunai' : 'Digital',
                            if (p.catatan.isNotEmpty) p.catatan,
                          ].join(' · '),
                        ),
                        onTap: vm.sibuk
                            ? null
                            : () => Navigator.pop(ctx, vm.draf(p)),
                        trailing: IconButton(
                          tooltip: 'Kelola favorit',
                          icon: const Icon(Icons.more_vert_rounded),
                          onPressed: vm.sibuk
                              ? null
                              : () => bukaAksi(
                                  ctx,
                                  p,
                                  template: true,
                                  edit: () => edit(p),
                                  hapus: () => _hapus(ctx, vm, p),
                                ),
                        ),
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      );
    },
  );
}
