// LAYER: ViewModel.
// Fungsi file: otak utama aplikasi. Memegang daftar transaksi, menjalankan CRUD lewat
// Repository, dan menyiapkan data siap tampil untuk Beranda, Riwayat, dan Rekap.
import 'package:flutter/foundation.dart';

import '../model/pengeluaran.dart';
import '../repository/pengeluaran_repository.dart';
import '../shared/format.dart';
import '../shared/status.dart';

/// Satu kelompok transaksi dalam satu hari beserta subtotalnya (US-04 AC-03).
/// Dipakai halaman Riwayat untuk menggambar satu kartu per hari.
class GrupHari {
  final DateTime tanggal;
  final List<Pengeluaran> items;
  const GrupHari(this.tanggal, this.items);

  /// Subtotal pengeluaran pada hari tersebut.
  int get total => items.totalNominal;
}

/// ViewModel utama. Mewarisi ChangeNotifier: setiap kali data berubah kita memanggil
/// notifyListeners(), lalu semua Consumer yang mendengarkan kelas ini otomatis
/// membangun ulang tampilannya. View tidak pernah memanggil Repository secara langsung.
class PengeluaranViewModel extends ChangeNotifier {
  /// Repository disuntikkan dari luar (di main.dart), bukan dibuat di sini,
  /// sehingga ViewModel tidak peduli apakah sumber datanya SQLite atau memori.
  final PengeluaranRepository _repo;
  PengeluaranViewModel(this._repo);

  /// Tahap pemuatan data dan pesan error bila gagal.
  Status status = Status.notStarted;
  String? pesanError;

  /// Daftar transaksi yang sedang ada di memori. Dibuat privat agar hanya bisa
  /// diubah lewat method di kelas ini; View hanya mendapat salinan yang tidak bisa diubah.
  List<Pengeluaran> _items = [];
  List<Pengeluaran> get items => List.unmodifiable(_items);

  // ---------------------- READ ----------------------

  /// Memuat semua transaksi dari Repository. Dipanggil sekali saat aplikasi dibuka.
  Future<void> muat() async {
    status = Status.loading;
    notifyListeners(); // beri tahu View supaya menampilkan indikator putar
    try {
      _items = await _repo.ambilSemua();
      status = Status.completed;
    } catch (e) {
      pesanError = e.toString();
      status = Status.error;
    }
    notifyListeners(); // beri tahu View bahwa data siap (atau gagal)
  }

  // ---------------------- CREATE, UPDATE, DELETE ----------------------

  /// Menyimpan transaksi baru, menambahkannya ke daftar, dan mengembalikan
  /// versi yang sudah punya id.
  Future<Pengeluaran> tambah(Pengeluaran p) async {
    final tersimpan = await _repo.tambah(p);
    _items = [tersimpan, ..._items]; // taruh di depan agar yang terbaru di atas
    notifyListeners();
    return tersimpan;
  }

  /// Memperbarui transaksi yang sudah ada. Id yang sama diganti dengan data baru.
  Future<void> ubah(Pengeluaran p) async {
    await _repo.ubah(p);
    _items = [for (final x in _items) x.id == p.id ? p : x];
    notifyListeners();
  }

  /// Menghapus transaksi berdasarkan id, lalu membuang dari daftar.
  Future<void> hapus(int id) async {
    await _repo.hapus(id);
    _items = _items.where((p) => p.id != id).toList();
    notifyListeners();
  }

  // ---------------------- DATA TURUNAN UNTUK VIEW ----------------------
  // Bagian ini adalah "logika bisnis" tampilan. Ditulis di ViewModel supaya
  // View cukup menampilkan hasilnya.

  /// Salinan daftar yang diurutkan dari waktu pencatatan terbaru.
  List<Pengeluaran> get _urutPencatatan =>
      [..._items]..sort((a, b) => b.dicatatPada.compareTo(a.dicatatPada));

  /// Beranda: total pengeluaran bulan berjalan, dihitung dari tanggal transaksi (US-06 AC-01).
  int get totalBulanIni {
    final now = DateTime.now();
    return _items
        .where(
          (p) => p.tanggal.year == now.year && p.tanggal.month == now.month,
        )
        .totalNominal;
  }

  /// Beranda: maksimal lima transaksi terbaru berdasarkan waktu pencatatan (US-06 AC-02).
  List<Pengeluaran> get terakhirDicatat => _urutPencatatan.take(5).toList();

  /// Metode awal pada form baru: Tunai untuk transaksi pertama, selanjutnya mengikuti
  /// metode transaksi yang terakhir disimpan (US-02 AC-05 dan AC-06).
  bool get tunaiTerakhir => _items.isEmpty ? true : _urutPencatatan.first.tunai;

  /// Riwayat: transaksi dikelompokkan per tanggal transaksi, tanggal terbaru di atas.
  /// Dalam satu tanggal diurutkan dari waktu pencatatan terbaru (US-04 AC-01 sampai AC-03).
  List<GrupHari> get riwayatPerHari {
    final urut = [..._items]
      ..sort((a, b) {
        final hari = hanyaTanggal(b.tanggal).compareTo(hanyaTanggal(a.tanggal));
        return hari != 0 ? hari : b.dicatatPada.compareTo(a.dicatatPada);
      });
    // Map mempertahankan urutan penambahan, jadi urutan hari tetap terbaru ke terlama
    final peta = <DateTime, List<Pengeluaran>>{};
    for (final p in urut) {
      peta.putIfAbsent(hanyaTanggal(p.tanggal), () => []).add(p);
    }
    return peta.entries.map((e) => GrupHari(e.key, e.value)).toList();
  }
}
