import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';
import 'package:project_mobile_app/view/pages/form_pengeluaran_page.dart';
import 'package:project_mobile_app/viewmodel/favorit_viewmodel.dart';
import 'package:project_mobile_app/viewmodel/pengeluaran_viewmodel.dart';
import 'package:project_mobile_app/shared/format.dart';

void main() {
  late FavoritViewModel vm;
  late PengeluaranViewModel data;
  late Pengeluaran awal;
  late PengeluaranRepositoryMemori repo;
  setUp(() async {
    // Arrange. Gunakan dua penyimpanan agar ID yang sama tetap independen.
    repo = PengeluaranRepositoryMemori();
    vm = FavoritViewModel(repo);
    data = PengeluaranViewModel(PengeluaranRepositoryMemori());
    awal = await data.tambah(
      Pengeluaran(
        nominal: 18000,
        kategori: Kategori.jajan,
        tunai: false,
        tanggal: DateTime(2025),
        catatan: 'Kopi',
      ),
    );
    await vm.tambah(awal);
  });
  tearDown(() {
    vm.dispose();
    data.dispose();
  });

  test('Draf menyalin isian tanpa ID dan memakai tanggal hari ini', () {
    final p = vm.draf(vm.items.single);
    expect(p.id, isNull);
    expect(hanyaTanggal(p.tanggal), hanyaTanggal(DateTime.now()));
    expect(
      [p.nominal, p.kategori, p.tunai, p.catatan],
      [18000, Kategori.jajan, false, 'Kopi'],
    );
    expect(data.items, [awal]);
  });

  test('Favorit yang sama tidak diduplikasi', () async {
    expect(await vm.tambah(awal), isFalse);
    expect((await repo.ambilSemua()).length, 1);
  });

  test('Ubah, muat kembali dan hapus favorit menjaga transaksi asli', () async {
    await vm.ubah(
      Pengeluaran(
        id: vm.items.single.id,
        nominal: 12000,
        kategori: Kategori.makanan,
        tunai: true,
        tanggal: DateTime.now(),
      ),
    );
    await vm.muat();
    expect(vm.items.single.nominal, 12000);
    await vm.hapus(vm.items.single.id!);
    expect(await repo.ambilSemua(), isEmpty);
    expect(data.items, [awal]);
  });

  testWidgets('Pilih favorit mengisi formulir tanpa menyimpan otomatis', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: vm),
          ChangeNotifierProvider.value(value: data),
        ],
        child: const MaterialApp(home: FormPengeluaranPage()),
      ),
    );
    await tester.tap(find.text('Pilih favorit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Rp18.000'));
    await tester.pumpAndSettle();
    expect(find.text('18.000'), findsOneWidget);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text(tanggalPendek(DateTime.now())), findsOneWidget);
    expect(data.items, [awal]);
  });
}
