// LAYER: View (widget yang dipakai ulang).
// Fungsi file: satu baris transaksi beserta dialog konfirmasi hapus.
import 'package:flutter/material.dart';

import '../../model/pengeluaran.dart';
import '../../shared/format.dart';
import '../../shared/warna.dart';

/// Menampilkan satu transaksi: ikon kategori, nama, metode (plus catatan bila ada), dan nominal.
/// Dipakai di Beranda (tanpa menu) dan Riwayat (dengan menu titik tiga Edit dan Hapus).
/// Widget ini hanya menampilkan data dan meneruskan aksi lewat callback, tanpa logika sendiri.
class ItemTransaksi extends StatelessWidget {
  final Pengeluaran pengeluaran;

  /// true menambahkan tanda minus di depan nominal (gaya tampilan Beranda).
  final bool minus;

  /// Aksi saat menu Edit atau Hapus dipilih. Kalau keduanya null, menu titik tiga disembunyikan.
  final VoidCallback? onEdit;
  final VoidCallback? onHapus;

  const ItemTransaksi({
    super.key,
    required this.pengeluaran,
    this.minus = false,
    this.onEdit,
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
          // Menu titik tiga (US-04 AC-05): hanya Edit dan Hapus.
          // Opsi Simpan sebagai Favorit baru ditambahkan saat US-08 dikerjakan.
          if (onEdit != null || onHapus != null)
            PopupMenuButton<String>(
              color: Warna.kartu,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              icon: const Icon(
                Icons.more_vert_rounded,
                color: Warna.teksRedup,
                size: 20,
              ),
              onSelected: (v) {
                if (v == 'edit') onEdit?.call();
                // Hapus tidak langsung dijalankan, harus lewat dialog konfirmasi
                if (v == 'hapus' && onHapus != null) {
                  konfirmasiHapus(context, onHapus!);
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, color: Warna.hijauUtama),
                      SizedBox(width: 10),
                      Text('Edit Pengeluaran'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'hapus',
                  child: Text(
                    'Hapus Pengeluaran',
                    style: TextStyle(color: Warna.merah),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

/// Dialog konfirmasi sebelum menghapus (US-04 AC-08 dan AC-09).
/// [onYa] hanya dijalankan kalau pengguna menekan Hapus. Menekan Batal menutup dialog
/// dan transaksi tetap tersimpan.
void konfirmasiHapus(BuildContext context, VoidCallback onYa) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Warna.kartu,
      icon: const CircleAvatar(
        radius: 28,
        backgroundColor: Color(0xFFFDE8E8),
        child: Icon(Icons.delete_outline_rounded, color: Warna.merah),
      ),
      title: const Text('Hapus pengeluaran ini?', textAlign: TextAlign.center),
      content: const Text(
        'Transaksi yang dihapus tidak dapat dikembalikan.',
        textAlign: TextAlign.center,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Warna.merah),
          onPressed: () {
            Navigator.pop(ctx); // tutup dialog dulu
            onYa(); // baru jalankan penghapusan
          },
          child: const Text('Hapus'),
        ),
      ],
    ),
  );
}
