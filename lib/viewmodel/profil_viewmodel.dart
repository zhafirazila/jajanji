import 'package:flutter/foundation.dart';

import '../repository/profil_repository.dart';

class ProfilViewModel extends ChangeNotifier {
  final ProfilRepository _repo;
  ProfilViewModel(this._repo);
  bool siap = false;
  bool selesai = false;
  bool gagalBaca = false;
  String nama = '';
  bool _menulis = false;
  bool _aktif = true;
  static String bersihkan(String nilai) =>
      nilai.trim().replaceAll(RegExp(r'\s+'), ' ');
  static String salam(String nilai) {
    final teks = bersihkan(nilai);
    return teks.isEmpty ? 'Halo! 👋' : 'Halo, $teks! 👋';
  }

  String get sapaan => salam(nama);

  Future<void> muat() async {
    try {
      final hasil = await _repo.baca();
      nama = hasil ?? '';
      selesai = hasil != null;
      gagalBaca = false;
    } catch (_) {
      gagalBaca = true;
    }
    siap = true;
    if (_aktif) notifyListeners();
  }

  Future<bool> simpan(String nilai) async {
    if (_menulis || !siap) return false;
    _menulis = true;
    try {
      final teks = bersihkan(nilai);
      await _repo.simpan(teks);
      nama = teks;
      selesai = true;
      gagalBaca = false;
      if (_aktif) notifyListeners();
      return true;
    } catch (_) {
      return false;
    } finally {
      _menulis = false;
    }
  }

  @override
  void dispose() {
    _aktif = false;
    super.dispose();
  }
}
