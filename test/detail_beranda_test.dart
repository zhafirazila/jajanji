import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_mobile_app/main.dart';
import 'package:project_mobile_app/model/kategori.dart';
import 'package:project_mobile_app/model/pengeluaran.dart';
import 'package:project_mobile_app/repository/pengeluaran_repository.dart';

void main() {
  testWidgets(
    'Nama dan contoh teks berada di tengah saat pertama membuka aplikasi',
    (t) async {
      await t.pumpWidget(JajanjiApp(repository: PengeluaranRepositoryMemori()));
      await t.pumpAndSettle();
      final kolom = t.widget<TextField>(find.byType(TextField));
      expect(kolom.textAlign, TextAlign.center);
      expect(kolom.decoration?.prefixIcon, isNull);
    },
  );
  testWidgets(
    'Detail Beranda dan konfirmasi hapus sejajar, batal menjaga transaksi',
    (t) async {
      final repo = PengeluaranRepositoryMemori();
      final p = await repo.tambah(
        Pengeluaran(
          kategori: Kategori.transportasi,
          nominal: 5000,
          tunai: true,
          tanggal: DateTime.now(),
          catatan: 'Bus kampus',
        ),
      );
      await t.pumpWidget(JajanjiApp(repository: repo));
      await t.pumpAndSettle();
      final kartu = find.byKey(ValueKey('terakhir-${p.id}'));
      await t.ensureVisible(kartu);
      await t.tap(kartu);
      await t.pumpAndSettle();
      void cek() {
        final info = t.getRect(
          find.byKey(const ValueKey('keterangan-transaksi')),
        );
        final nominal = t.getRect(
          find.byKey(const ValueKey('nominal-transaksi')),
        );
        final panel = t.getRect(
          find.byKey(const ValueKey('ringkasan-transaksi')),
        );
        expect(nominal.center.dy, closeTo(info.center.dy, 1));
        expect(panel.right - nominal.right, inInclusiveRange(12, 17));
        expect(find.text('Bus kampus'), findsOneWidget);
      }

      cek();
      await t.tap(find.text('Hapus pengeluaran'));
      await t.pumpAndSettle();
      cek();
      await t.tap(find.text('Batal'));
      await t.pumpAndSettle();
      expect(await repo.ambilSemua(), hasLength(1));
    },
  );
}
