// LAYER: View (widget yang dipakai ulang).
// Fungsi file: satu baris transaksi beserta dialog konfirmasi hapus.
import 'package:flutter/material.dart';

import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import '../../shared/warna.dart';
import 'aksi_transaksi.dart';

/// Menampilkan satu transaksi: ikon kategori, nama, metode (plus catatan bila ada), dan nominal.
/// Dipakai di Beranda (tanpa menu) dan Riwayat (dengan menu titik tiga Edit dan Hapus).
/// Widget ini hanya menampilkan data dan meneruskan aksi lewat callback, tanpa logika sendiri.
class ItemTransaksi extends StatelessWidget {
  final Pengeluaran pengeluaran;

  /// true menambahkan tanda minus di depan nominal (gaya tampilan Beranda).
  final bool minus;

  /// Aksi saat menu Edit atau Hapus dipilih. Kalau keduanya null, menu titik tiga disembunyikan.
  final VoidCallback? onFavorit;
  final VoidCallback? onEdit;
  final VoidCallback? onHapus;

  const ItemTransaksi({
    super.key,
    required this.pengeluaran,
    this.minus = false,
    this.onEdit,
    this.onFavorit,
    this.onHapus,
  });

  @override
  Widget build(BuildContext context) {
    final p = pengeluaran;
    final metode = p.tunai ? 'Tunai' : 'Digital';
    // Catatan hanya ditampilkan kalau diisi (US-04 AC-04)
    final keterangan = p.catatan.isEmpty ? metode : '$metode · ${p.catatan}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // Kotak ikon berwarna sesuai kategori
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: p.kategori.warna.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(p.kategori.ikon, color: p.kategori.warna),
          ),
          const SizedBox(width: 12),
          // Expanded membuat kolom teks mengisi sisa ruang, sehingga catatan panjang
          // terpotong dengan titik tiga dan tidak membuat layout overflow
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p.kategori.nama,
                  style: const TextStyle(
                    color: Warna.teks,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  keterangan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Warna.teksRedup, fontSize: 12),
                ),
              ],
            ),
          ),
          Text(
            '${minus ? '-' : ''}${rupiah(p.nominal)}',
            style: const TextStyle(
              color: Warna.teks,
              fontWeight: FontWeight.w700,
            ),
          ),
          // Riwayat menyediakan aksi transaksi dan template (US-08).
          if (onEdit != null || onHapus != null || onFavorit != null)
            IconButton(
              tooltip: 'Kelola transaksi',
              icon: const Icon(Icons.more_vert_rounded, color: Warna.teksRedup),
              onPressed: () => bukaAksi(
                context,
                p,
                edit: onEdit,
                favorit: onFavorit,
                hapus: onHapus,
              ),
            ),
        ],
      ),
    );
  }
}
