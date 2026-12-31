import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/main.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';
import 'package:project_mobile_app/repository/profil_repository.dart';
import 'package:project_mobile_app/viewmodel/profil_viewmodel.dart';

class _Gagal extends ProfilRepositoryMemori {
  @override
  Future<void> simpan(String nama) async {
    throw Exception('Gagal menulis');
  }
}

void main() {
  test('Nama bersih tetap tersedia saat profil dimuat ulang', () async {
    final repo = ProfilRepositoryMemori();
    final awal = ProfilViewModel(repo);
    await awal.muat();
    expect(awal.selesai, isFalse);
    await awal.simpan('  Rina   Ayu  ');
    final berikut = ProfilViewModel(repo);
    await berikut.muat();
    expect(berikut.sapaan, 'Halo, Rina Ayu! 👋');
    await berikut.simpan('  ');
    expect(berikut.sapaan, 'Halo! 👋');
    expect(await repo.baca(), '');
    awal.dispose();
    berikut.dispose();
  });
  test('Penulisan gagal tidak mengubah sapaan', () async {
    final vm = ProfilViewModel(_Gagal());
    await vm.muat();
    expect(await vm.simpan('Rina'), isFalse);
    expect(vm.sapaan, 'Halo! 👋');
    vm.dispose();
  });
  testWidgets('Lewati tetap berlaku saat belum punya transaksi', (
    tester,
  ) async {
    final repo = ProfilRepositoryMemori();
    Future<void> buka() async {
      await tester.pumpWidget(
        JajanjiApp(
          key: UniqueKey(),
          repository: PengeluaranRepositoryMemori(),
          profil: repo,
        ),
      );
      await tester.pumpAndSettle();
    }

    await buka();
    await tester.ensureVisible(find.text('Lewati'));
    await tester.tap(find.text('Lewati'));
    await tester.pumpAndSettle();
    await buka();
    expect(find.text('Halo! 👋'), findsOneWidget);
    expect(find.text('Lewati'), findsNothing);
  });
  testWidgets('Nama dari Welcome bisa diedit dan dihapus', (tester) async {
    await tester.pumpWidget(
      JajanjiApp(repository: PengeluaranRepositoryMemori()),
    );
    await tester.pumpAndSettle();
    Future<void> tekan(Finder target) async {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tester.enterText(find.byType(TextField), 'Rina');
    await tekan(find.text('Mulai Mencatat'));
    expect(find.text('Halo, Rina! 👋'), findsOneWidget);
    await tekan(find.text('Pengaturan'));
    await tekan(find.text('Nama panggilan'));
    await tester.enterText(find.byType(TextField), 'Ayu');
    await tekan(find.text('Simpan perubahan'));
    await tekan(find.text('Beranda'));
    expect(find.text('Halo, Ayu! 👋'), findsOneWidget);
    await tekan(find.text('Pengaturan'));
    await tekan(find.text('Nama panggilan'));
    await tekan(find.text('Hapus nama'));
    await tekan(find.text('Beranda'));
    expect(find.text('Halo! 👋'), findsOneWidget);
  });
  testWidgets('Pengguna lama langsung masuk tanpa mengubah transaksi', (
    tester,
  ) async {
    final repo = PengeluaranRepositoryMemori();
    await repo.tambah(
      Pengeluaran(
        nominal: 10000,
        tunai: true,
        tanggal: DateTime.now(),
        kategori: Kategori.jajan,
      ),
    );
    await tester.pumpWidget(JajanjiApp(repository: repo));
    await tester.pumpAndSettle();
    expect(find.text('Halo! 👋'), findsOneWidget);
    expect((await repo.ambilSemua()).single.nominal, 10000);
  });
}
