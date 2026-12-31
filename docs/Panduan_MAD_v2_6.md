# Jajanji MAD v2.6 • Navigasi dan layar awal

Patch kumulatif untuk jajanji-main (1).zip atau v2.5.1. Simpan perubahan lokal di Git, lalu gabungkan lib, test dan docs dengan folder yang sudah ada. Pertahankan file lain. Patch tidak mengganti pubspec.yaml atau skema database. Panduan ini menggantikan petunjuk posisi tombol di v2.5.1.

## Coba alur pengguna baru tanpa menghapus data

Jalankan dari direktori project pada terminal PowerShell. Gunakan ID perangkat dari flutter devices bila lebih dari satu perangkat terhubung.

```powershell
flutter pub get
flutter analyze
flutter test --reporter expanded --concurrency=1
flutter run -t lib/pratinjau.dart
```

Mode DEMO menggunakan repository memori untuk profil, transaksi, dan favorit. Data contoh tidak bertahan setelah aplikasi dimulai ulang. Tekan R di terminal flutter run untuk mengulang dari Welcome. Tekan q untuk berhenti. Selalu pasang kembali versi normal sebelum memakai aplikasi untuk menyimpan data atau menguji persistensi.

```powershell
flutter run -t lib/main.dart
```

## Pilot di HP dan tablet

1. Coba isi nama dan lewati pada dua sesi demo terpisah. Saat keyboard aktif, pastikan kolom nama dapat dijangkau dan tombol bawah tidak tertutup. Coba juga nama panjang.
2. Pilih Pengaturan lalu Nama panggilan. Periksa pratinjau sapaan, simpan, kembali ke Beranda. Ulangi dengan Hapus nama.
3. Dari setiap tab pilih + Catat, lalu tekan kembali. Tab sebelumnya harus tetap aktif. Simpan satu pengeluaran dan pilih Lihat Riwayat.
4. Ketuk ⋮ pada transaksi. Cek nominal, tanggal, metode dan kategori. Coba Edit dan Simpan sebagai favorit. Gunakan favorit melalui + Catat lalu Pilih favorit.
5. Pilih Hapus pengeluaran lalu Batal. Periksa data dan subtotal. Ulangi dengan konfirmasi menggunakan transaksi contoh. Hapus favorit secara terpisah dan periksa transaksi tetap utuh.
6. Uji filter dan rekap. Di versi normal, tutup lalu buka aplikasi untuk memastikan data lokal tetap tersedia.

## Catatan laporan

Catat adalah aksi untuk membuka formulir, empat tab lainnya adalah halaman. Catat menggantikan tombol tambah di Beranda dan Riwayat kosong. Perubahan pra-uji ini berasal dari tinjauan pengembang. Saat pengujian pengguna, amati apakah peserta menemukan Catat tanpa arahan. Pisahkan waktu pencarian tombol dari waktu mengisi formulir. Pengaturan memuat nama panggilan. Pengingat harian US-07 belum termasuk.
