import 'package:flutter/foundation.dart';

import '../model/kategori.dart';
import '../shared/format.dart';
import 'pengeluaran_viewmodel.dart';

/// US-09. Null berarti semua kategori atau semua tanggal.
/// Hanya data tampilan yang disaring, sehingga Beranda dan Rekap tetap utuh.
class FilterRiwayatViewModel extends ChangeNotifier {
  Kategori? _kategori;
  DateTime? _awal;
  DateTime? _akhir;
  Kategori? get kategori => _kategori;
  DateTime? get awal => _awal;
  DateTime? get akhir => _akhir;
  bool get aktif => _kategori != null || _awal != null;

  // Tolak rentang yang tidak valid sebelum mengganti filter aktif.
  bool terapkan({Kategori? kategori, DateTime? awal, DateTime? akhir}) {
    if ((awal == null) != (akhir == null)) return false;
    final dari = awal == null ? null : hanyaTanggal(awal);
    final sampai = akhir == null ? null : hanyaTanggal(akhir);
    if (dari != null &&
        sampai != null &&
        (dari.isAfter(sampai) ||
            sampai.isAfter(hanyaTanggal(DateTime.now())))) {
      return false;
    }
    _kategori = kategori;
    _awal = dari;
    _akhir = sampai;
    notifyListeners();
    return true;
  }

  void reset() {
    terapkan();
  }

  List<GrupHari> saring(List<GrupHari> sumber) {
    if (!aktif) return sumber;
    final hasil = <GrupHari>[];
    for (final grup in sumber) {
      final hari = hanyaTanggal(grup.tanggal);
      if (_awal != null && (hari.isBefore(_awal!) || hari.isAfter(_akhir!))) {
        continue;
      }
      final cocok = grup.items
          .where((p) => _kategori == null || p.kategori == _kategori)
          .toList();
      // GrupHari.total menjumlahkan hanya transaksi yang lolos.
      if (cocok.isNotEmpty) hasil.add(GrupHari(hari, cocok));
    }
    return hasil;
  }
}
