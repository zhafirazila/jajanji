# Jajanji MAD v2.5.1 • Nama panggilan opsional

Patch untuk project dari jajanji-main (1).zip. Sudah termasuk filter dan favorit. Simpan perubahan lokal di Git sebelum menggabungkan folder lib, test, dan docs. Pertahankan folder lain, pubspec.yaml dan pubspec.lock. Tidak ada paket tambahan.

## Verifikasi di terminal project

```powershell
flutter pub get
flutter analyze
flutter test --reporter expanded --concurrency=1
flutter run
```

Ada 28 kasus uji dalam project setelah penggabungan, termasuk 5 kasus profil dan 2 kasus posisi tombol. Angka ini jumlah kasus yang ditulis. Gunakan hasil terminal sebagai bukti pelaksanaan.

## Cek di Android sebelum sesi pengguna

1. Perbarui aplikasi lama tanpa uninstall. Bila sudah ada transaksi, pastikan langsung masuk ke Beranda dan total tidak berubah.
2. Ketuk ikon roda gigi. Isi nama contoh, simpan, tutup dan buka aplikasi. Cek sapaan. Hapus nama lalu pastikan Beranda menampilkan “Halo! 👋”. Periksa riwayat dan favorit tetap sama.
3. Pada emulator atau instalasi uji baru, pilih Lewati. Buka ulang sebelum mencatat transaksi. Welcome seharusnya tidak muncul lagi. Jangan menghapus data utama untuk mencoba alur ini.
4. Gunakan instalasi uji baru untuk mencoba Mulai Mencatat dengan nama. Nama maksimal 24 karakter. Gunakan nama samaran dalam rekaman dan ganti atau hapus nama antarpartisipan.

Profil Android disimpan di jajanji_profil.db, terpisah dari database transaksi dan favorit. Pilihan kosong menandakan onboarding selesai. Pratinjau web memakai memori sehingga nama hilang setelah reload. Pengaturan versi ini hanya mengelola nama. Pengingat harian belum tersedia.


## Perubahan tampilan dan catatan proposal

Tombol utama berada di bawah area isi. Pada Beranda dan Riwayat kosong, tombol tambah berada di atas navigasi. Pada layar pendek, coba gulir isi sambil mengecek apakah tombol tetap terjangkau. Coba juga keyboard, ukuran huruf besar, orientasi mendatar, dialog filter dan halaman sukses.

Usulan untuk proposal revisi bila fitur dipertahankan

> Pada iterasi sebelum pengujian pengguna, Jajanji menambahkan nama panggilan opsional untuk mempersonalisasi sapaan di Beranda. Pengguna dapat melewati pengisian, mengubah nama, atau menghapusnya melalui Pengaturan. Pencatatan tetap dapat dilakukan tanpa akun. Aksi utama ditempatkan secara konsisten di bagian bawah layar untuk memudahkan pengguna menemukannya.

Uji asumsi ini dengan mengamati apakah pengguna bisa mulai mencatat tanpa memasukkan nama. Hitung waktu onboarding terpisah dari durasi pengisian transaksi.
