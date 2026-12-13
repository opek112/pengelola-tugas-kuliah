import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Membuka database SQLite dan membuat skema tabel.
/// [pathDb] bisa diisi saat tes (mis. file sementara atau inMemoryDatabasePath).
class DatabaseHelper {
  DatabaseHelper({this.pathDb});

  static final DatabaseHelper instance = DatabaseHelper();

  static const _namaDb = 'pengelola_tugas.db';
  static const _versi = 1;

  final String? pathDb;
  Database? _db;

  Future<Database> get database async => _db ??= await _buka();

  Future<Database> _buka() async {
    final path = pathDb ?? join(await getDatabasesPath(), _namaDb);
    return openDatabase(
      path,
      version: _versi,
      // Foreign key di SQLite MATI secara default, wajib dinyalakan.
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _onCreate,
    );
  }

  static Future<void> _onCreate(Database db, int versi) async {
    await db.execute('''
      CREATE TABLE mata_kuliah (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        nama  TEXT NOT NULL,
        dosen TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE tugas (
        id             INTEGER PRIMARY KEY AUTOINCREMENT,
        mata_kuliah_id INTEGER NOT NULL,
        judul          TEXT NOT NULL,
        deskripsi      TEXT,
        tenggat        INTEGER NOT NULL,
        status         TEXT NOT NULL DEFAULT 'belum',
        FOREIGN KEY (mata_kuliah_id) REFERENCES mata_kuliah (id)
          ON DELETE RESTRICT
      )
    ''');
  }

  Future<void> tutup() async {
    await _db?.close();
    _db = null;
  }
}
