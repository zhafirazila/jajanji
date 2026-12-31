import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/main.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';
import 'package:project_mobile_app/view/pages/pengaturan_page.dart';

void main() {
  late PengeluaranRepositoryMemori repo;
  setUp(() async {
    repo = PengeluaranRepositoryMemori();
    await repo.tambah(
      Pengeluaran(
        nominal: 12000,
        kategori: Kategori.jajan,
        tunai: true,
        tanggal: DateTime.now(),
      ),
    );
  });
  Future<void> tekan(WidgetTester t, Finder target) async {
    await t.tap(target);
    await t.pumpAndSettle();
  }

  testWidgets('Catat dari Pengaturan kembali ke tab semula saat dibatalkan', (
    t,
  ) async {
    await t.pumpWidget(JajanjiApp(repository: repo));
    await t.pumpAndSettle();
    await tekan(t, find.text('Pengaturan'));
    await tekan(t, find.text('Catat'));
    expect(find.text('Tambah Pengeluaran'), findsOneWidget);
    await t.binding.handlePopRoute();
    await t.pumpAndSettle();
    expect(find.byType(PengaturanPage), findsOneWidget);
    expect((await repo.ambilSemua()).length, 1);
  });
  testWidgets('Hapus memerlukan konfirmasi dan Batal mempertahankan data', (
    t,
  ) async {
    await t.pumpWidget(JajanjiApp(repository: repo));
    await t.pumpAndSettle();
    await tekan(t, find.text('Riwayat'));
    for (final batal in [true, false]) {
      await tekan(t, find.byTooltip('Kelola transaksi'));
      expect(find.text('Edit pengeluaran'), findsOneWidget);
      expect(find.text('Simpan sebagai favorit'), findsOneWidget);
      await tekan(t, find.text('Hapus pengeluaran'));
      expect(find.text('Hapus pengeluaran?'), findsOneWidget);
      expect(await repo.ambilSemua(), hasLength(1));
      await tekan(t, find.text(batal ? 'Batal' : 'Hapus pengeluaran'));
      expect(await repo.ambilSemua(), hasLength(batal ? 1 : 0));
    }
  });
}
