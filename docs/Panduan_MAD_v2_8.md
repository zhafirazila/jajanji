# Jajanji MAD • Kandidat uji Android v2.8

Versi ini mencakup pengingat Android v2.7 dan revisi halaman sukses. Gunakan pada branch uji sebelum dipakai untuk sesi pengguna. Simpan semua perubahan lokal di Git terlebih dahulu. Gabungkan lib, test, docs dan android ke project. Jangan menghapus folder yang ada. Empat berkas Android di bawah android/app/src/main mencakup AndroidManifest.xml, MainActivity.kt, PengingatReceiver.kt dan res/drawable/ic_catat.xml. Paket Android harus sama dengan project yang dikirim, com.example.project_mobile_app. Jika ada modifikasi lokal pada manifest atau MainActivity, gabungkan perubahannya secara manual.

## Verifikasi build
Hentikan aplikasi sepenuhnya lalu jalankan dari root project.

```powershell
flutter pub get
flutter analyze
flutter test --reporter expanded --concurrency=1
flutter build apk --debug
flutter run -t lib/main.dart
```

Mode pratinjau tidak menjadwalkan notifikasi. Untuk pengguna lama, langsung buka Pengaturan → Pengingat harian. Gunakan instalasi uji baru untuk melihat penawaran pertama tanpa menghapus data pribadi.

## Uji perangkat
1. Simpan transaksi pertama. Pilih Nanti Saja. Periksa transaksi tetap ada dan penawaran tidak berulang pada transaksi kedua.
2. Pada instalasi uji lain, pilih Aktifkan dan jam. Jika sistem meminta izin, coba tolak. Pastikan pengingat nonaktif dan transaksi tetap ada. Periksa pengaturan izin. Setelah mengizinkan notifikasi, aktifkan lagi dan pilih jam.
3. Tutup aplikasi secara normal tanpa Paksa Berhenti. Tunggu notifikasi dan cek apakah ketukan membuka aplikasi dengan akses + Catat. Alarm lokal memakai waktu perkiraan. Android dapat menunda notifikasi, terutama dalam mode hemat baterai.
4. Ubah jam, pastikan tidak ada dua jadwal. Periksa hari berikutnya, termasuk saat sudah mencatat transaksi. Nyalakan ulang HP, buka kunci dan cek notifikasi berikutnya. Nonaktifkan pengingat dan periksa jadwal dibatalkan.
5. Catat versi Android, jam yang dipilih, waktu aktual notifikasi serta hasil tiap langkah. Tes Dart dengan layanan tiruan tidak memverifikasi pengiriman notifikasi Android.

Implementasi memakai Provider, MethodChannel Flutter dan Kotlin Android. Tidak ada paket pub tambahan. Notifikasi menggunakan izin standar Android dan receiver untuk pemulihan jadwal, tanpa meminta izin alarm presisi. Perangkat uji perlu mendukung kompilasi Android. Jangan gunakan kandidat ini sebagai versi sesi sebelum uji perangkat selesai.

## Cek sebelum sesi pengguna
- Mulai dari Riwayat. Catat Transportasi Rp5.000 Tunai. Setelah menutup penawaran pengingat jika muncul, periksa nominal, ikon dan metode pembayaran.
- Tekan Catat lagi. Nominal dan catatan harus kosong. Metode mengikuti transaksi terakhir. Catat Jajan Rp12.000 Digital lalu tekan Kembali ke Beranda. Total bulan berjalan harus bertambah Rp17.000.
- Ketuk transaksi terbaru, cek detail, lalu coba hapus dan pilih Batal. Pastikan transaksi tetap ada.
- Dari Riwayat, simpan transaksi baru lalu gunakan Back Android di halaman sukses. Pastikan kembali ke Riwayat dan transaksi hanya muncul satu kali.
- Simpan tangkapan layar dan commit versi yang benar-benar diuji sebagai bukti MVP awal. Untuk tiga peserta gunakan data contoh dan catat keberhasilan, bantuan, waktu, serta komentar tiap tugas.
