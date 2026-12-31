import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';
import 'package:project_mobile_app/view/pages/riwayat_page.dart';
import 'package:project_mobile_app/viewmodel/filter_riwayat_viewmodel.dart';
import 'package:project_mobile_app/viewmodel/pengeluaran_viewmodel.dart';

void main() {
  final satu = DateTime(2025, 12, 31);
  final dua = DateTime(2026, 1, 1);
  late PengeluaranViewModel data;
  late FilterRiwayatViewModel vm;
  setUp(() async {
    // Arrange: transaksi lintas tahun dan dua kategori pada hari yang sama.
    data = PengeluaranViewModel(PengeluaranRepositoryMemori());
    vm = FilterRiwayatViewModel();
    for (final (hari, kategori, nominal) in [
      (satu, Kategori.jajan, 8000),
      (dua, Kategori.jajan, 15000),
      (dua, Kategori.makanan, 25000),
    ]) {
      await data.tambah(
        Pengeluaran(
          kategori: kategori,
          nominal: nominal,
          tunai: true,
          tanggal: hari,
        ),
      );
    }
  });
  tearDown(() {
    vm.dispose();
    data.dispose();
  });

  test('Kategori menghitung ulang subtotal tanpa mengubah sumber', () {
    // Act
    vm.terapkan(kategori: Kategori.jajan);
    final hasil = vm.saring(data.riwayatPerHari);
    // Assert
    expect(hasil.map((g) => g.total), [15000, 8000]);
    expect(data.riwayatPerHari.first.total, 40000);
  });

  test('Tanggal tunggal mencakup seluruh hari', () {
    vm.terapkan(awal: dua, akhir: dua);
    expect(vm.saring(data.riwayatPerHari).single.total, 40000);
  });

  test('Rentang gabungan menyertakan kedua batas dan menjaga urutan', () {
    vm.terapkan(awal: satu, akhir: dua, kategori: Kategori.jajan);
    expect(vm.saring(data.riwayatPerHari).map((g) => g.total), [15000, 8000]);
    vm.terapkan(awal: satu, akhir: satu, kategori: Kategori.makanan);
    expect(vm.saring(data.riwayatPerHari), isEmpty);
  });

  test('Rentang terbalik, sebagian, atau masa depan ditolak', () {
    vm.terapkan(kategori: Kategori.jajan);
    expect(vm.terapkan(awal: dua, akhir: satu), isFalse);
    expect(vm.terapkan(awal: dua), isFalse);
    expect(
      vm.terapkan(
        awal: satu,
        akhir: DateTime.now().add(const Duration(days: 2)),
      ),
      isFalse,
    );
    expect(vm.kategori, Kategori.jajan);
  });

  test('Hapus filter mengembalikan semua transaksi setelah hasil kosong', () {
    vm.terapkan(kategori: Kategori.hiburan);
    expect(vm.saring(data.riwayatPerHari), isEmpty);
    vm.reset();
    expect(vm.aktif, isFalse);
    expect(vm.saring(data.riwayatPerHari).first.total, 40000);
  });

  testWidgets('Riwayat menampilkan hasil kosong lalu memulihkan subtotal', (
    tester,
  ) async {
    // Arrange
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: data,
        child: const MaterialApp(home: Scaffold(body: RiwayatPage())),
      ),
    );
    // Act
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Hiburan'));
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
    // Assert
    expect(find.textContaining('Tidak ada transaksi'), findsOneWidget);
    await tester.tap(find.text('Hapus semua filter'));
    await tester.pumpAndSettle();
    expect(find.text('Total: Rp40.000'), findsOneWidget);
  });
}
