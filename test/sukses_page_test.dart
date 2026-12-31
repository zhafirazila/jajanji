import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/main.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';
import 'package:project_mobile_app/view/pages/sukses_page.dart';

void main() {
  for (final aksi in ['Catat lagi', 'Kembali ke Beranda', 'Back Android']) {
    testWidgets('Sesudah simpan, $aksi tidak menggandakan transaksi', (
      t,
    ) async {
      // Satu transaksi awal agar penawaran pengingat pertama tidak muncul.
      final repo = PengeluaranRepositoryMemori();
      await repo.tambah(
        Pengeluaran(
          nominal: 1000,
          kategori: Kategori.jajan,
          tunai: true,
          tanggal: DateTime.now(),
        ),
      );
      await t.pumpWidget(JajanjiApp(repository: repo));
      await t.pumpAndSettle();
      Future<void> tekan(String label) async {
        final target = find.text(label);
        await t.ensureVisible(target);
        await t.pumpAndSettle();
        await t.tap(target);
        await t.pumpAndSettle();
      }

      Future<void> kembali() async {
        await t.binding.handlePopRoute();
        await t.pumpAndSettle();
      }

      await tekan('Riwayat');
      await tekan('Catat');
      await t.enterText(find.byType(TextFormField).first, '5000');
      await tekan('Transportasi');
      await tekan('Simpan Pengeluaran');
      expect(find.byType(SuksesPage), findsOneWidget);
      expect(find.text('Rp5.000'), findsOneWidget);
      expect(find.text('Transportasi · Tunai'), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
      if (aksi == 'Back Android') {
        await kembali();
      } else {
        await tekan(aksi);
        if (aksi == 'Catat lagi') {
          expect(find.text('Tambah Pengeluaran'), findsOneWidget);
          expect(
            t
                .widget<EditableText>(find.byType(EditableText).first)
                .controller
                .text,
            isEmpty,
          );
          await kembali();
        }
      }
      expect(find.byType(SuksesPage), findsNothing);
      expect(find.text('Tambah Pengeluaran'), findsNothing);
      expect(
        find.text(
          aksi == 'Kembali ke Beranda'
              ? 'Terakhir Dicatat'
              : 'Riwayat Pengeluaran',
        ),
        findsOneWidget,
      );
      expect(await repo.ambilSemua(), hasLength(2));
    });
  }
}
