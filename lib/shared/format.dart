// LAYER: Shared.
// Fungsi file: kumpulan fungsi kecil untuk memformat angka dan tanggal agar tampil
// rapi di layar. Ditulis manual supaya tidak perlu menambah package intl.

/// Nama bulan singkat, indeks 0 sampai 11 (Jan sampai Des).
const namaBulanPendek = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// Nama bulan lengkap, dipakai di judul halaman Rekap.
const namaBulanPanjang = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

/// Memberi titik pemisah ribuan: 1240000 menjadi "1.240.000".
/// Regex mencari posisi yang diikuti kelipatan tiga digit sampai akhir angka,
/// lalu menyisipkan titik di posisi itu.
String ribuan(int n) =>
    n.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => '.');

/// Format Rupiah: 1240000 menjadi "Rp1.240.000".
String rupiah(int n) => 'Rp${ribuan(n)}';

/// Format tanggal singkat: "15 Jan 2026".
String tanggalPendek(DateTime d) =>
    '${d.day} ${namaBulanPendek[d.month - 1]} ${d.year}';

/// Membuang jam, menit, dan detik dari sebuah DateTime.
/// Dipakai supaya dua transaksi di hari yang sama dianggap tanggal yang sama
/// saat dikelompokkan di Riwayat.
DateTime hanyaTanggal(DateTime d) => DateTime(d.year, d.month, d.day);

/// Judul kelompok di Riwayat: "Hari ini, ...", "Kemarin, ...", atau tanggal biasa.
String labelHari(DateTime d) {
  // Selisih dihitung dari tanggal saja (tanpa jam) agar hasilnya akurat
  final selisih = hanyaTanggal(DateTime.now())
      .difference(hanyaTanggal(d))
      .inDays;
  if (selisih == 0) return 'Hari ini, ${tanggalPendek(d)}';
  if (selisih == 1) return 'Kemarin, ${tanggalPendek(d)}';
  return tanggalPendek(d);
}
