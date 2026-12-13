// LAYER: Shared.
// Fungsi file: mengubah isi kolom nominal menjadi berpemisah ribuan saat pengguna mengetik.
// Memenuhi US-01 AC-02 (nominal ditampilkan dengan pemisah ribuan).
import 'package:flutter/services.dart';

/// Contoh: pengguna mengetik 25000, kolom langsung menampilkan 25.000.
/// Aturannya: hanya angka yang diterima, maksimal 10 digit, dan angka nol di depan dibuang.
class RibuanInputFormatter extends TextInputFormatter {
  /// Dipanggil Flutter setiap isi kolom berubah. [newValue] adalah isi baru,
  /// dan nilai yang dikembalikan menjadi isi kolom yang sebenarnya.
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // 1) Ambil angkanya saja (titik dan huruf dibuang)
    var digit = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    // 2) Batasi 10 digit agar tidak melebihi kapasitas int di database
    if (digit.length > 10) digit = digit.substring(0, 10);
    // 3) Buang angka nol di depan ("05" menjadi "5"), tetapi "0" tunggal dibiarkan
    digit = digit.replaceFirst(RegExp(r'^0+(?=\d)'), '');
    if (digit.isEmpty) return const TextEditingValue(text: '');

    // 4) Sisipkan titik ribuan
    final teks = digit.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (m) => '.',
    );
    return TextEditingValue(
      text: teks,
      // Kursor selalu di akhir teks supaya posisinya tidak melompat
      selection: TextSelection.collapsed(offset: teks.length),
    );
  }
}
