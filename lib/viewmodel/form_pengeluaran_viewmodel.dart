// LAYER: ViewModel.
// Fungsi file: mengelola state dan aturan validasi untuk form Tambah dan Edit Pengeluaran.
// Dibuat baru setiap halaman form dibuka, jadi isinya selalu segar.
import 'package:flutter/foundation.dart';

import '../model/kategori.dart';
import '../model/pengeluaran.dart';
import '../shared/format.dart';

/// ViewModel form. Aturan bisnis seperti "nominal harus lebih dari Rp0" ditulis di sini,
/// bukan di View, sehingga halaman hanya bertugas menampilkan pesan error-nya.
class FormPengeluaranViewModel extends ChangeNotifier {
  /// Transaksi yang sedang diedit. Null berarti form dalam mode tambah.
  final Pengeluaran? awal;

  Kategori? _kategori; // null pada form baru: kategori belum terpilih (US-01 AC-08)
  bool _tunai;
  DateTime _tanggal;

  /// Pesan error kategori yang ditampilkan di bawah grid kategori. Null berarti tidak ada error.
  String? errorKategori;

  /// [tunaiDefault] adalah metode awal untuk form baru (lihat tunaiTerakhir di ViewModel utama).
  /// Pada mode edit, semua nilai diambil dari transaksi yang diedit.
  FormPengeluaranViewModel({this.awal, required bool tunaiDefault})
      : _kategori = awal?.kategori,
        _tunai = awal?.tunai ?? tunaiDefault,
        _tanggal = awal?.tanggal ?? DateTime.now();

  bool get modeEdit => awal != null;
  Kategori? get kategori => _kategori;
  bool get tunai => _tunai;
  DateTime get tanggal => _tanggal;

  /// Memilih satu kategori (hanya satu yang bisa aktif, US-02 AC-03).
  void pilihKategori(Kategori k) {
    _kategori = k;
    errorKategori = null; // pesan error hilang begitu pengguna memilih
    notifyListeners();
  }

  /// true untuk Tunai, false untuk Digital (US-02 AC-07).
  void pilihMetode(bool tunai) {
    _tunai = tunai;
    notifyListeners();
  }

  /// Mengubah tanggal transaksi. Tanggal masa depan ditolak (US-03 AC-03).
  void pilihTanggal(DateTime tanggal) {
    if (tanggal.isAfter(DateTime.now())) return;
    _tanggal = tanggal;
    notifyListeners();
  }

  /// Validator untuk kolom nominal. Mengembalikan pesan error, atau null kalau valid.
  /// Titik ribuan dibuang dulu sebelum angkanya dibaca.
  String? validasiNominal(String? teks) {
    if (teks == null || teks.isEmpty) return 'Nominal tidak boleh kosong';
    final nilai = int.tryParse(teks.replaceAll('.', ''));
    if (nilai == null || nilai <= 0) return 'Nominal harus lebih dari Rp0';
    return null;
  }

  /// Memastikan kategori sudah dipilih sebelum menyimpan (US-01 AC-04).
  /// Mengembalikan true kalau valid, dan mengisi pesan error kalau belum.
  bool validasiKategori() {
    errorKategori = _kategori == null ? 'Pilih satu kategori' : null;
    notifyListeners();
    return _kategori != null;
  }

  /// Menyusun objek Pengeluaran dari isi form. Hanya dipanggil setelah semua validasi lolos,
  /// itu sebabnya _kategori! aman dipakai. Pada mode edit, id dan waktu pencatatan asli
  /// dipertahankan, sedangkan pada mode tambah keduanya dibuat baru.
  Pengeluaran bangun({required String nominal, required String catatan}) {
    return Pengeluaran(
      id: awal?.id,
      kategori: _kategori!,
      nominal: int.parse(nominal.replaceAll('.', '')),
      tunai: _tunai,
      tanggal: hanyaTanggal(_tanggal),
      dicatatPada: awal?.dicatatPada,
      catatan: catatan.trim(),
    );
  }
}