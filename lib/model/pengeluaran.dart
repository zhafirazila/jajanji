// LAYER: Model (entity).
// Fungsi file: mewakili satu transaksi pengeluaran dan cara mengubahnya
// dari/ke format database (Map). Tidak ada logika tampilan di sini.
import 'package:equatable/equatable.dart';

import '../shared/format.dart';
import 'kategori.dart';

/// Entity transaksi pengeluaran.
/// Memakai Equatable (seperti contoh dosen) agar dua objek dengan isi yang sama
/// dianggap setara, tanpa perlu menulis operator == secara manual.
class Pengeluaran extends Equatable {
  /// Penanda unik di database. Null untuk transaksi yang baru dibuat dari form,
  /// lalu diisi otomatis oleh database saat disimpan.
  final int? id;

  final Kategori kategori;

  /// Jumlah uang dalam Rupiah, bilangan bulat tanpa desimal (US-01 AC-02).
  final int nominal;

  /// true berarti Tunai, false berarti Digital. Hanya label, bukan dompet bersaldo.
  final bool tunai;

  /// Tanggal transaksi pilihan pengguna. Dipakai untuk Riwayat, Rekap, dan total Beranda.
  final DateTime tanggal;

  /// Waktu transaksi pertama kali dicatat. Dipakai untuk urutan "Terakhir Dicatat"
  /// dan tidak berubah walaupun transaksi diedit (sesuai bab 6.2 proposal).
  final DateTime dicatatPada;

  /// Catatan opsional, kosong kalau tidak diisi.
  final String catatan;

  Pengeluaran({
    this.id,
    required this.kategori,
    required this.nominal,
    required this.tunai,
    required this.tanggal,
    DateTime? dicatatPada,
    this.catatan = '',
  }) : dicatatPada =
           dicatatPada ??
           DateTime.now(); // transaksi baru otomatis dicatat "sekarang"

  /// Membuat objek dari satu baris hasil query SQLite.
  /// Kolom di database bertipe sederhana (teks dan angka), jadi perlu dikonversi:
  /// kategori dari nama teks, tunai dari angka 0 atau 1, tanggal dari teks ISO.
  factory Pengeluaran.fromMap(Map<String, Object?> map) => Pengeluaran(
    id: map['id'] as int?,
    kategori: Kategori.values.byName(map['kategori'] as String),
    nominal: map['nominal'] as int,
    tunai: (map['tunai'] as int) == 1,
    tanggal: DateTime.parse(map['tanggal'] as String),
    dicatatPada: DateTime.parse(map['dicatat_pada'] as String),
    catatan: (map['catatan'] as String?) ?? '',
  );

  /// Kebalikannya: mengubah objek menjadi Map agar bisa disimpan ke SQLite.
  Map<String, Object?> toMap() => {
    // id sengaja tidak dikirim untuk data baru supaya database membuatnya sendiri
    if (id != null) 'id': id,
    'kategori': kategori.name,
    'nominal': nominal,
    'tunai': tunai ? 1 : 0, // SQLite tidak punya tipe boolean
    'tanggal': hanyaTanggal(tanggal)
        .toIso8601String(), // jam dibuang, hanya tanggal
    'dicatat_pada': dicatatPada.toIso8601String(),
    'catatan': catatan,
  };

  /// Salinan objek dengan id baru. Dipakai Repository setelah database
  /// memberi id pada transaksi yang baru disimpan.
  Pengeluaran copyWith({int? id}) => Pengeluaran(
    id: id ?? this.id,
    kategori: kategori,
    nominal: nominal,
    tunai: tunai,
    tanggal: tanggal,
    dicatatPada: dicatatPada,
    catatan: catatan,
  );

  /// Daftar properti yang dibandingkan Equatable saat menguji kesetaraan dua objek.
  @override
  List<Object?> get props => [
    id,
    kategori,
    nominal,
    tunai,
    tanggal,
    dicatatPada,
    catatan,
  ];
}

/// Extension supaya sekumpulan transaksi bisa langsung dijumlahkan:
/// daftar.totalNominal. Dipakai di total bulanan, subtotal harian, dan rekap.
extension TotalPengeluaran on Iterable<Pengeluaran> {
  int get totalNominal => fold<int>(0, (jumlah, p) => jumlah + p.nominal);
}
