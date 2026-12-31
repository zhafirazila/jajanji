import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Kontrak kecil untuk mengisolasi penjadwalan Android dari View dan tes.
abstract class LayananPengingat {
  Future<int> baca();
  Future<bool> tawar();
  Future<int> ubah(int menit);
  Future<void> izin();
}

class PengingatAndroid implements LayananPengingat {
  static const _kanal = MethodChannel('jajanji/pengingat');
  @override
  Future<int> baca() async => await _kanal.invokeMethod<int>('baca') ?? -1;
  @override
  Future<bool> tawar() async =>
      await _kanal.invokeMethod<bool>('tawar') ?? false;
  @override
  Future<int> ubah(int menit) async =>
      await _kanal.invokeMethod<int>('ubah', menit) ?? -1;
  @override
  Future<void> izin() => _kanal.invokeMethod<void>('izin');
}

class PengingatViewModel extends ChangeNotifier {
  PengingatViewModel(this.layanan);
  final LayananPengingat? layanan;
  bool get tersedia => layanan != null;
  int menit = -1;
  bool get aktif => menit >= 0;
  bool sibuk = false;
  bool _hidup = true;
  String? pesan;
  String get label => aktif
      ? '${(menit ~/ 60).toString().padLeft(2, '0')}:${(menit % 60).toString().padLeft(2, '0')}'
      : 'Nonaktif';

  Future<bool> tawar() async {
    try {
      return await layanan?.tawar() ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> proses([int? pilihan]) async {
    final api = layanan;
    if (api == null || sibuk) return;
    sibuk = true;
    notifyListeners();
    try {
      final hasil = pilihan == null
          ? await api.baca()
          : await api.ubah(pilihan);
      menit = hasil;
      pesan = hasil == -2
          ? 'Notifikasi belum diizinkan. Izinkan di Android, lalu aktifkan lagi.'
          : null;
    } catch (_) {
      pesan = 'Pengingat belum bisa diperbarui. Coba lagi.';
    } finally {
      sibuk = false;
      if (_hidup) notifyListeners();
    }
  }

  Future<void> bukaIzin() async {
    try {
      await layanan?.izin();
    } catch (_) {
      pesan = 'Buka Setelan Android, lalu izinkan notifikasi Jajanji.';
      if (_hidup) notifyListeners();
    }
  }

  @override
  void dispose() {
    _hidup = false;
    super.dispose();
  }
}
