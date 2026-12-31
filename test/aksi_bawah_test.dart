import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/main.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';
import 'package:project_mobile_app/repository/profil_repository.dart';

void main() {
  for (final ukuran in [const Size(360, 720), const Size(800, 1100)]) {
    testWidgets('Aksi profil tetap di bawah pada lebar ${ukuran.width}', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = ukuran;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        JajanjiApp(
          repository: PengeluaranRepositoryMemori(),
          profil: ProfilRepositoryMemori(),
        ),
      );
      await tester.pumpAndSettle();
      final mulai = find.text('Mulai Mencatat');
      final lewati = find.text('Lewati');
      final posisi = tester.getCenter(mulai);
      expect(tester.getCenter(lewati).dy, closeTo(ukuran.height - 36, 4));
      expect(posisi.dy, lessThan(tester.getCenter(lewati).dy));
      await tester.drag(find.byType(TextField), const Offset(0, -150));
      await tester.pumpAndSettle();
      expect(tester.getCenter(mulai), posisi);
      await tester.enterText(find.byType(TextField), 'Rina');
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      await tester.pumpAndSettle();
      expect(tester.getCenter(lewati).dy, closeTo(ukuran.height - 280 - 36, 4));
      expect(tester.takeException(), isNull);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(mulai);
      await tester.pumpAndSettle();
      expect(find.text('Catat'), findsOneWidget);
      expect(find.text('Tambah Pengeluaran'), findsNothing);
      await tester.tap(find.text('Pengaturan'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Nama panggilan'));
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('Simpan perubahan')).dy,
        closeTo(posisi.dy, 4),
      );
      expect(
        tester.getCenter(find.text('Hapus nama')).dy,
        closeTo(ukuran.height - 36, 4),
      );
      expect(tester.takeException(), isNull);
    });
  }
}
