# Jajanji

Jajanji adalah aplikasi Android untuk mencatat pengeluaran pribadi, ditujukan bagi mahasiswa dan Gen Z yang membayar secara tunai maupun digital. Aplikasi ini dibuat dari proposal AFL 1 dan pada tahap ini mengerjakan enam user story berprioritas Must Have (US-01 sampai US-06): mencatat pengeluaran, memilih kategori dan metode pembayaran, mengatur tanggal, melihat riwayat beserta edit dan hapus, rekap bulanan, serta ringkasan di Beranda. Seluruh data disimpan di perangkat dengan SQLite sehingga aplikasi berjalan tanpa internet.

## Pola MVVM dan Komponennya

MVVM (Model View ViewModel) memisahkan aplikasi menjadi tiga lapisan agar tampilan tidak bercampur dengan logika dan data. Model berisi struktur data dan akses data. Pada Jajanji, entity Pengeluaran dan enum Kategori ada di folder model, sedangkan Repository berada di folder repository dan menjadi satu-satunya bagian yang menyentuh database SQLite untuk operasi tambah, baca, ubah, dan hapus. View adalah antarmuka berupa halaman dan widget Flutter. View hanya menampilkan data dan meneruskan aksi pengguna, tanpa menghitung atau menyimpan apa pun sendiri. ViewModel adalah penghubung keduanya. Kelas ini mewarisi ChangeNotifier, menyimpan state, menjalankan validasi dan perhitungan seperti total bulanan dan rekap, lalu memanggil notifyListeners agar View yang dibungkus Consumer otomatis diperbarui.

Alurnya begini: pengguna mengisi form di View, View meneruskan isinya ke FormPengeluaranViewModel untuk divalidasi, PengeluaranViewModel memanggil Repository untuk menyimpan ke SQLite, lalu perubahan state membuat Beranda, Riwayat, dan Rekap menampilkan data terbaru.

Proposal awal menyebut Riverpod dan Drift. Untuk tugas ini saya menyesuaikannya dengan ketentuan dosen, yaitu package provider dengan ChangeNotifier dan Consumer, serta sqflite untuk database. Karena akses data tetap terpusat di Repository, penggantian ke Drift nanti tidak mengubah View.

## Struktur Folder

```
lib/
  main.dart
  shared/        warna, format angka dan tanggal, status, formatter nominal
  model/         kategori.dart, pengeluaran.dart
  repository/    pengeluaran_repository.dart
  viewmodel/     pengeluaran, form pengeluaran, rekap, navigasi
  view/pages/    halaman aplikasi
  view/widgets/  komponen yang dipakai ulang
```

## Cara Menjalankan

Pastikan Flutter SDK dan Android Studio sudah terpasang, lalu jalankan `flutter doctor` dan pastikan bagian Android toolchain bertanda centang. Clone repository ini, buka terminal di folder proyek, kemudian jalankan perintah berikut.

```
flutter pub get
flutter run
```

Pilih emulator Android atau HP Android asli sebagai perangkat. Penyimpanan SQLite hanya bekerja di perangkat Android. Jika aplikasi dijalankan di Chrome, data memakai penyimpanan sementara di memori dan akan hilang saat aplikasi ditutup.

## AFL 3 - Unit Testing

Pengujian dilakukan pada dua fitur inti Jajanji yang telah dikembangkan sebelumnya. Kedua fitur dipilih karena logikanya berada pada ViewModel sehingga dapat diuji secara terisolasi tanpa menjalankan antarmuka atau membuka database SQLite.

### 1. Validasi pencatatan pengeluaran

File: `test/form_pengeluaran_viewmodel_test.dart`

Logika yang diuji adalah `validasiNominal()`, `validasiKategori()`, dan perubahan pilihan melalui `pilihKategori()` pada `FormPengeluaranViewModel`. Nominal harus berupa angka positif, sedangkan kategori wajib dipilih sebelum transaksi disimpan. Pengujian mencakup enam skenario: nominal valid dengan pemisah ribuan, nominal kosong, nominal nol, nominal bukan angka, kategori belum dipilih, dan kategori terpilih setelah terjadi kesalahan validasi.

### 2. Perhitungan rekap pengeluaran bulanan

File: `test/rekap_viewmodel_test.dart`

Logika yang diuji adalah `hitung()` pada `RekapViewModel` serta perhitungan `persen()` pada hasil `RekapBulanan`. Lima skenario mencakup total bulanan, pembagian dan persentase metode pembayaran, pengecualian transaksi di luar periode, kondisi tanpa transaksi, serta agregasi dan pengurutan kategori. Data uji dibuat di memori berdasarkan bulan yang sedang dipilih agar tidak bergantung pada tanggal tertentu atau database perangkat.

### Pendekatan dan cara menjalankan

Pengujian menggunakan `flutter_test`, dengan `setUp()` untuk menyiapkan objek baru sebelum setiap test, `test()` untuk mendefinisikan skenario, dan `expect()` untuk memeriksa hasil. Setiap skenario mengikuti Arrange–Act–Assert. `tearDown()` digunakan untuk membebaskan ViewModel setelah pengujian. Terdapat 11 skenario pada dua fitur; cakupan ini terbatas pada logika yang dipilih, bukan seluruh aplikasi.

Jalankan dari direktori utama proyek:

```bash
flutter pub get
flutter analyze
flutter test --reporter expanded --concurrency=1
```

### Hasil pengujian

Pengujian dijalankan melalui terminal pada 14 Desember 2026.

| Fitur | Jumlah test case | Lulus | Gagal |
| --- | ---: | ---: | ---: |
| Validasi pencatatan pengeluaran | 6 | 6 | 0 |
| Perhitungan rekap pengeluaran bulanan | 5 | 5 | 0 |
| **Total** | **11** | **11** | **0** |

`flutter analyze`: No issues found!

`flutter test --reporter expanded --concurrency=1`: +11: All tests passed!

Seluruh skenario yang dirancang berhasil (100% test pass rate). Angka tersebut menunjukkan tingkat kelulusan skenario pengujian, bukan persentase cakupan seluruh kode aplikasi.

## Refleksi

Lewat tugas ini saya akhirnya paham kenapa MVVM sering disebut membuat kode lebih rapi. Awalnya semua tampilan dan logika Jajanji saya tulis dalam satu file dan terasa cepat, tetapi begitu fitur edit, hapus, dan rekap bulanan masuk, file itu sulit dibaca dan sulit diubah. Setelah dipisah menjadi Model, Repository, ViewModel, dan View, tiap bagian punya tugas yang jelas. Misalnya aturan nominal harus lebih dari nol cukup ditulis di ViewModel form, sedangkan halaman hanya menampilkan pesan kesalahannya. Tantangan terbesar saya adalah menyesuaikan rancangan proposal dengan ketentuan tugas, karena proposal menyebut Riverpod dan Drift sedangkan tugas meminta Provider dan ChangeNotifier. Saya juga sempat kesulitan menyiapkan Android toolchain di laptop dan baru tahu bahwa sqflite tidak berjalan di Chrome, sehingga pengujian harus memakai emulator Android.
