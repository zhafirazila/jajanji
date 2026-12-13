// LAYER: ViewModel.
// Fungsi file: menyimpan bulan yang sedang dilihat di halaman Rekap dan menghitung
// ringkasannya (total, pembagian Tunai/Digital, rincian kategori). Mendukung US-05.
import 'package:flutter/foundation.dart';

import '../model/kategori.dart';
import '../model/pengeluaran.dart';
import '../shared/format.dart';

/// Hasil perhitungan rekap untuk satu bulan. Objek ini yang langsung ditampilkan View.
class RekapBulanan {
  final String label; // contoh: "November 2026"
  final int total;
  final int tunai;

  /// Total per kategori, sudah diurutkan dari yang terbesar.
  final List<MapEntry<Kategori, int>> perKategori;

  const RekapBulanan({
    required this.label,
    required this.total,
    required this.tunai,
    required this.perKategori,
  });

  /// Digital dihitung dari selisih, jadi pasti konsisten dengan total.
  int get digital => total - tunai;

  /// True kalau bulan tersebut belum punya transaksi (US-05 AC-06).
  bool get kosong => total == 0;

  /// Persentase yang dibulatkan, sehingga jumlah semua persen bisa sedikit
  /// berbeda dari 100 (sesuai catatan di US-05).
  int persen(int nilai) => total == 0 ? 0 : (nilai / total * 100).round();
}

/// ViewModel Rekap: mengatur pemilihan bulan dan perhitungan rekap.
class RekapViewModel extends ChangeNotifier {
  /// Bulan paling awal yang boleh dilihat (sama dengan batas pemilih tanggal di form).
  static final _bulanPertama = DateTime(2020, 1);

  /// Tanggal 1 bulan ini, dipakai sebagai nilai awal dan batas maju.
  static DateTime _bulanSekarang() {
    final n = DateTime.now();
    return DateTime(n.year, n.month);
  }

  DateTime _bulan = _bulanSekarang();
  DateTime get bulan => _bulan;

  /// Tombol panah kiri aktif selama belum mencapai bulan pertama.
  bool get bisaMundur => _bulan.isAfter(_bulanPertama);

  /// Tombol panah kanan aktif selama belum mencapai bulan ini (tidak bisa melihat masa depan).
  bool get bisaMaju => _bulan.isBefore(_bulanSekarang());

  /// Pindah ke bulan sebelumnya. DateTime otomatis menangani pergantian tahun,
  /// misalnya bulan ke-0 dibaca sebagai Desember tahun sebelumnya.
  void bulanSebelumnya() {
    if (!bisaMundur) return;
    _bulan = DateTime(_bulan.year, _bulan.month - 1);
    notifyListeners();
  }

  /// Pindah ke bulan berikutnya.
  void bulanBerikutnya() {
    if (!bisaMaju) return;
    _bulan = DateTime(_bulan.year, _bulan.month + 1);
    notifyListeners();
  }

  /// Menghitung rekap dari seluruh transaksi untuk bulan yang dipilih.
  /// Pengelompokan memakai tanggal transaksi, bukan waktu pencatatan.
  RekapBulanan hitung(List<Pengeluaran> data) {
    final bulanIni = data.where(
      (p) => p.tanggal.year == _bulan.year && p.tanggal.month == _bulan.month,
    );

    // Menjumlahkan nominal per kategori
    final perKategori = <Kategori, int>{};
    for (final p in bulanIni) {
      perKategori[p.kategori] = (perKategori[p.kategori] ?? 0) + p.nominal;
    }
    final urut = perKategori.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return RekapBulanan(
      label: '${namaBulanPanjang[_bulan.month - 1]} ${_bulan.year}',
      total: bulanIni.totalNominal,
      tunai: bulanIni.where((p) => p.tunai).totalNominal,
      perKategori: urut,
    );
  }
}
