import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/viewmodel/form_pengeluaran_viewmodel.dart';

void main() {
  late FormPengeluaranViewModel vm;

  setUp(() {
    // Arrange: setiap test menggunakan form baru.
    vm = FormPengeluaranViewModel(tunaiDefault: true);
  });

  tearDown(() {
    vm.dispose();
  });

  group('Validasi pencatatan pengeluaran', () {
    test('Nominal positif dengan pemisah ribuan diterima', () {
      // Arrange
      const nominal = '25.000';
      // Act
      final hasil = vm.validasiNominal(nominal);
      // Assert: null berarti tidak ada pesan kesalahan.
      expect(hasil, isNull);
    });

    test('Nominal kosong ditolak', () {
      // Arrange
      const nominal = '';
      // Act
      final hasil = vm.validasiNominal(nominal);
      // Assert
      expect(hasil, 'Nominal tidak boleh kosong');
    });

    test('Nominal nol ditolak', () {
      // Arrange
      const nominal = '0';
      // Act
      final hasil = vm.validasiNominal(nominal);
      // Assert
      expect(hasil, 'Nominal harus lebih dari Rp0');
    });

    test('Nominal bukan angka ditolak', () {
      // Arrange
      const nominal = 'abc';
      // Act
      final hasil = vm.validasiNominal(nominal);
      // Assert
      expect(hasil, 'Nominal harus lebih dari Rp0');
    });

    test('Kategori belum dipilih ditolak', () {
      // Arrange: form baru dari setUp belum memiliki kategori.
      // Act
      final hasil = vm.validasiKategori();
      // Assert
      expect(hasil, isFalse);
      expect(vm.errorKategori, 'Pilih satu kategori');
    });

    test('Kategori terpilih diterima dan pesan error hilang', () {
      // Arrange: buat kondisi form dengan pesan error kategori.
      vm.validasiKategori();
      const kategori = Kategori.makanan;
      // Act
      vm.pilihKategori(kategori);
      final hasil = vm.validasiKategori();
      // Assert
      expect(hasil, isTrue);
      expect(vm.kategori, kategori);
      expect(vm.errorKategori, isNull);
    });
  });
}
