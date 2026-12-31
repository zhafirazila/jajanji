import 'package:flutter/material.dart';

import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import 'soft_glass.dart';

enum _Pilihan { edit, favorit, hapus }

/// Menu dan konfirmasi berbagi ringkasan sehingga target hapus tetap terlihat.
Future<void> bukaAksi(
  BuildContext context,
  Pengeluaran data, {
  VoidCallback? edit,
  VoidCallback? favorit,
  VoidCallback? hapus,
  bool template = false,
}) async {
  final jenis = template ? 'favorit' : 'pengeluaran';
  const merah = Color(0xFFBB3037);
  Future<T?> lembar<T>(List<Widget> Function(BuildContext) isi) =>
      showModalBottomSheet<T>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: SoftGlass.canvas,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        builder: (ctx) => SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: SizedBox(
                    width: 42,
                    child: Divider(height: 12, thickness: 4),
                  ),
                ),
                const SizedBox(height: 12),
                ...isi(ctx),
                TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: SoftGlass.emerald,
                  ),
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Batal',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  final ringkas = GlassSurface(
    key: const ValueKey('ringkasan-transaksi'),
    padding: const EdgeInsets.all(14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(data.kategori.ikon, color: data.kategori.warna),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            key: const ValueKey('keterangan-transaksi'),
            children: [
              Text(
                data.kategori.nama,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: SoftGlass.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                [
                  data.tunai ? 'Tunai' : 'Digital',
                  if (!template) tanggalPendek(data.tanggal),
                ].join(' · '),
                style: const TextStyle(color: SoftGlass.muted, fontSize: 13),
              ),
              if (data.catatan.isNotEmpty) ...[
                const SizedBox(height: 3),
                Text(
                  data.catatan,
                  style: const TextStyle(color: SoftGlass.muted, fontSize: 13),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                rupiah(data.nominal),
                key: const ValueKey('nominal-transaksi'),
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: SoftGlass.emerald,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );
  final pilih = await lembar<_Pilihan>((ctx) {
    Widget baris(String judul, IconData ikon, Color warna, _Pilihan nilai) =>
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: warna.withValues(alpha: .11),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(ikon, color: warna),
          ),
          title: Text(
            judul,
            style: TextStyle(
              color: nilai == _Pilihan.hapus ? merah : SoftGlass.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
          onTap: () => Navigator.pop(ctx, nilai),
        );
    return [
      ringkas,
      const SizedBox(height: 10),
      if (edit != null)
        baris(
          'Edit $jenis',
          Icons.edit_outlined,
          SoftGlass.emerald,
          _Pilihan.edit,
        ),
      if (favorit != null)
        baris(
          'Simpan sebagai favorit',
          Icons.star_outline_rounded,
          const Color(0xFFB87800),
          _Pilihan.favorit,
        ),
      if (hapus != null)
        baris(
          'Hapus $jenis',
          Icons.delete_outline_rounded,
          merah,
          _Pilihan.hapus,
        ),
      const SizedBox(height: 8),
    ];
  });
  if (!context.mounted || pilih == null) return;
  if (pilih == _Pilihan.edit) {
    edit?.call();
    return;
  }
  if (pilih == _Pilihan.favorit) {
    favorit?.call();
    return;
  }
  final ya = await lembar<bool>(
    (ctx) => [
      const Icon(Icons.delete_outline_rounded, color: merah, size: 38),
      const SizedBox(height: 10),
      Text(
        'Hapus $jenis?',
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 22,
          color: SoftGlass.ink,
        ),
      ),
      const SizedBox(height: 16),
      ringkas,
      const SizedBox(height: 14),
      Text(
        template
            ? 'Transaksi di Riwayat tetap tersimpan.'
            : 'Transaksi ini tidak bisa dikembalikan.',
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 20),
      FilledButton(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 52),
          backgroundColor: merah,
          foregroundColor: Colors.white,
        ),
        onPressed: () => Navigator.pop(ctx, true),
        child: Text('Hapus $jenis'),
      ),
    ],
  );
  if (context.mounted && ya == true) hapus?.call();
}
