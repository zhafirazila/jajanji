import 'package:flutter/foundation.dart';

import '../model/pengeluaran.dart';
import '../repository/pengeluaran_repository.dart';

/// US-08. Repository khusus favorit memiliki ruang ID sendiri.
/// Template hanya menyalin isian yang bisa dipakai ulang.
class FavoritViewModel extends ChangeNotifier {
  final PengeluaranRepository _repo;
  FavoritViewModel(this._repo);

  List<Pengeluaran> _items = [];
  List<Pengeluaran> get items => List.unmodifiable(_items);
  bool sibuk = false;
  bool gagalMuat = false;

  Future<void> muat() async {
    if (sibuk) return;
    sibuk = true;
    notifyListeners();
    try {
      _items = await _repo.ambilSemua();
      gagalMuat = false;
    } catch (_) {
      gagalMuat = true;
    } finally {
      sibuk = false;
      notifyListeners();
    }
  }

  Pengeluaran draf(Pengeluaran p) => Pengeluaran(
    kategori: p.kategori,
    nominal: p.nominal,
    tunai: p.tunai,
    catatan: p.catatan,
    tanggal: DateTime.now(),
  );

  bool _sama(Pengeluaran a, Pengeluaran b) =>
      a.nominal == b.nominal &&
      a.tunai == b.tunai &&
      a.kategori == b.kategori &&
      a.catatan == b.catatan;

  Future<void> _jalankan(Future<void> Function() aksi) async {
    if (sibuk || gagalMuat) throw StateError('Favorit belum siap');
    sibuk = true;
    notifyListeners();
    try {
      await aksi();
    } finally {
      sibuk = false;
      notifyListeners();
    }
  }

  Future<bool> tambah(Pengeluaran p) async {
    if (_items.any((x) => _sama(x, p))) return false;
    await _jalankan(() async {
      final baru = await _repo.tambah(draf(p));
      _items = [baru, ..._items];
    });
    return true;
  }

  Future<bool> ubah(Pengeluaran p) async {
    if (_items.any((x) => x.id != p.id && _sama(x, p))) return false;
    await _jalankan(() async {
      if (!_items.any((x) => x.id == p.id)) {
        throw StateError('Favorit tidak ditemukan');
      }
      await _repo.ubah(p);
      _items = [
        for (final x in _items)
          if (x.id == p.id) p else x,
      ];
    });
    return true;
  }

  Future<void> hapus(int id) => _jalankan(() async {
    await _repo.hapus(id);
    _items = _items.where((x) => x.id != id).toList();
  });
}
