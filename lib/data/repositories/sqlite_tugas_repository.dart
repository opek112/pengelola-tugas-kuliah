import 'package:sqflite/sqflite.dart';

import '../database_helper.dart';
import '../models/mata_kuliah.dart';
import '../models/tugas.dart';
import 'tugas_repository.dart';

/// Satu-satunya tempat query SQL berada.
class SqliteTugasRepository implements TugasRepository {
  SqliteTugasRepository(this._helper);

  final DatabaseHelper _helper;

  static const _selectTugas = '''
    SELECT t.*, m.nama AS nama_mata_kuliah
    FROM tugas t
    JOIN mata_kuliah m ON m.id = t.mata_kuliah_id
  ''';

  @override
  Future<List<Tugas>> getAllTugas() async {
    final db = await _helper.database;
    final rows = await db.rawQuery('$_selectTugas ORDER BY t.tenggat ASC');
    return rows.map(Tugas.fromMap).toList();
  }

  @override
  Future<List<Tugas>> getTugasByMatkul(int mataKuliahId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      '$_selectTugas WHERE t.mata_kuliah_id = ? ORDER BY t.tenggat ASC',
      [mataKuliahId],
    );
    return rows.map(Tugas.fromMap).toList();
  }

  @override
  Future<int> insertTugas(Tugas tugas) async {
    final db = await _helper.database;
    return db.insert('tugas', tugas.toMap());
  }

  @override
  Future<void> updateTugas(Tugas tugas) async {
    final db = await _helper.database;
    await db.update(
      'tugas',
      tugas.toMap(),
      where: 'id = ?',
      whereArgs: [tugas.id],
    );
  }

  @override
  Future<void> deleteTugas(int id) async {
    final db = await _helper.database;
    await db.delete('tugas', where: 'id = ?', whereArgs: [id]);
  }

  @override
  Future<List<MataKuliah>> getAllMatkul() async {
    final db = await _helper.database;
    final rows = await db.query('mata_kuliah', orderBy: 'nama ASC');
    return rows.map(MataKuliah.fromMap).toList();
  }

  @override
  Future<int> insertMatkul(MataKuliah matkul) async {
    final db = await _helper.database;
    return db.insert('mata_kuliah', matkul.toMap());
  }

  @override
  Future<void> updateMatkul(MataKuliah matkul) async {
    final db = await _helper.database;
    await db.update(
      'mata_kuliah',
      matkul.toMap(),
      where: 'id = ?',
      whereArgs: [matkul.id],
    );
  }

  /// Pilihan integritas: DIBLOKIR bila masih punya tugas (ON DELETE RESTRICT).
  @override
  Future<void> deleteMatkul(int id) async {
    final db = await _helper.database;
    final jumlah =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM tugas WHERE mata_kuliah_id = ?',
            [id],
          ),
        ) ??
        0;
    if (jumlah > 0) throw MataKuliahMasihDipakaiException(jumlah);
    await db.delete('mata_kuliah', where: 'id = ?', whereArgs: [id]);
  }
}
