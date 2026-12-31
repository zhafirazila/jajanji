// LAYER: Repository.
// Fungsi file: satu-satunya tempat yang berhubungan dengan penyimpanan data (CRUD).
// ViewModel tidak tahu apakah datanya di SQLite atau di memori, ia hanya memanggil
// method di kelas abstrak PengeluaranRepository. Inilah inti Repository Pattern.
import 'package:sqflite/sqflite.dart';

import '../model/pengeluaran.dart';

/// Kontrak operasi data transaksi. Sengaja dibuat abstrak supaya sumber data
/// bisa diganti (misalnya ke Drift) tanpa mengubah ViewModel dan View.
abstract class PengeluaranRepository {
  /// Read: mengambil semua transaksi.
  Future<List<Pengeluaran>> ambilSemua();

  /// Create: menyimpan transaksi baru dan mengembalikannya lengkap dengan id.
  Future<Pengeluaran> tambah(Pengeluaran p);

  /// Update: memperbarui transaksi yang sudah ada berdasarkan id.
  Future<void> ubah(Pengeluaran p);

  /// Delete: menghapus transaksi berdasarkan id.
  Future<void> hapus(int id);
}

/// Implementasi utama: menyimpan data permanen di database SQLite pada perangkat.
/// Data tetap ada walaupun aplikasi ditutup (US-01 AC-09) dan tidak butuh internet (local-first).
class PengeluaranRepositorySqlite implements PengeluaranRepository {
  final String _file;
  PengeluaranRepositorySqlite() : _file = 'jajanji.db';
  PengeluaranRepositorySqlite.favorit() : _file = 'jajanji_favorit.db';

  static const _tabel = 'pengeluaran';

  /// Database dibuka sekali saja saat pertama dibutuhkan (lazy), lalu dipakai ulang.
  /// Menyimpan Future (bukan Database) mencegah database terbuka dua kali
  /// kalau dua pemanggilan terjadi hampir bersamaan.
  Future<Database>? _dbFuture;
  Future<Database> get _db => _dbFuture ??= _bukaDatabase();

  /// Membuka file database. Kalau file belum ada, onCreate membuat tabelnya.
  Future<Database> _bukaDatabase() async {
    final lokasi = '${await getDatabasesPath()}/$_file';
    return openDatabase(
      lokasi,
      version: 1,
      onCreate: (db, versi) => db.execute('''
        CREATE TABLE $_tabel (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          kategori TEXT NOT NULL,
          nominal INTEGER NOT NULL,
          tunai INTEGER NOT NULL,
          tanggal TEXT NOT NULL,
          dicatat_pada TEXT NOT NULL,
          catatan TEXT NOT NULL DEFAULT ''
        )
      '''),
    );
  }

  @override
  Future<List<Pengeluaran>> ambilSemua() async {
    final db = await _db;
    // Urut dari tanggal terbaru; kalau tanggal sama, dari waktu pencatatan terbaru
    final baris = await db.query(
      _tabel,
      orderBy: 'tanggal DESC, dicatat_pada DESC',
    );
    return baris.map(Pengeluaran.fromMap).toList();
  }

  @override
  Future<Pengeluaran> tambah(Pengeluaran p) async {
    final db = await _db;
    final id = await db.insert(
      _tabel,
      p.toMap(),
    ); // insert mengembalikan id baris baru
    return p.copyWith(id: id);
  }

  @override
  Future<void> ubah(Pengeluaran p) async {
    final db = await _db;
    // Tanda tanya diisi dari whereArgs, ini mencegah SQL injection
    await db.update(_tabel, p.toMap(), where: 'id = ?', whereArgs: [p.id]);
  }

  @override
  Future<void> hapus(int id) async {
    final db = await _db;
    await db.delete(_tabel, where: 'id = ?', whereArgs: [id]);
  }
}

/// Implementasi sementara yang menyimpan data di memori.
/// Hanya dipakai saat pratinjau di Chrome karena sqflite tidak mendukung web.
/// Data hilang begitu aplikasi ditutup.
class PengeluaranRepositoryMemori implements PengeluaranRepository {
  final List<Pengeluaran> _data = [];
  int _idBerikut = 1; // meniru AUTOINCREMENT milik database

  @override
  Future<List<Pengeluaran>> ambilSemua() async => List.of(_data);

  @override
  Future<Pengeluaran> tambah(Pengeluaran p) async {
    final baru = p.copyWith(id: _idBerikut++);
    _data.add(baru);
    return baru;
  }

  @override
  Future<void> ubah(Pengeluaran p) async {
    final i = _data.indexWhere((x) => x.id == p.id);
    if (i != -1) _data[i] = p;
  }

  @override
  Future<void> hapus(int id) async => _data.removeWhere((p) => p.id == id);
}
