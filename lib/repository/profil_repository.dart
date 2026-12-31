import 'package:sqflite/sqflite.dart';

/// null = belum pernah memilih, string kosong = sudah memilih tanpa nama.
abstract class ProfilRepository {
  Future<String?> baca();
  Future<void> simpan(String nama);
}

class ProfilRepositoryMemori implements ProfilRepository {
  String? _nama;
  @override
  Future<String?> baca() async => _nama;
  @override
  Future<void> simpan(String nama) async {
    _nama = nama;
  }
}

class ProfilRepositorySqlite implements ProfilRepository {
  Future<Database> _buka() async => openDatabase(
    '${await getDatabasesPath()}/jajanji_profil.db',
    version: 1,
    onCreate: (db, _) => db.execute(
      'CREATE TABLE profil (id INTEGER PRIMARY KEY CHECK(id=1), nama TEXT NOT NULL)',
    ),
  );

  @override
  Future<String?> baca() async {
    final rows = await (await _buka()).query('profil', limit: 1);
    return rows.isEmpty ? null : rows.first['nama'] as String;
  }

  @override
  Future<void> simpan(String nama) async {
    await (await _buka()).insert('profil', {
      'id': 1,
      'nama': nama,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
