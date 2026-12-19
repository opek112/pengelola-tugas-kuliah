// TES (penyimpanan / persistensi) - Anggota 1
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:pengelola_tugas/data/database_helper.dart';
import 'package:pengelola_tugas/data/models/mata_kuliah.dart';
import 'package:pengelola_tugas/data/models/tugas.dart';
import 'package:pengelola_tugas/data/repositories/sqlite_tugas_repository.dart';
import 'package:pengelola_tugas/data/repositories/tugas_repository.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  late Directory dir;
  late String pathDb;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('tugas_test_');
    pathDb = p.join(dir.path, 'test.db');
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  final tenggat = DateTime(2026, 12, 31, 23, 59);

  test('data tetap ada setelah database ditutup lalu dibuka kembali', () async {
    final helper1 = DatabaseHelper(pathDb: pathDb);
    final repo1 = SqliteTugasRepository(helper1);
    final idMk = await repo1.insertMatkul(const MataKuliah(nama: 'PPB'));
    await repo1.insertTugas(
      Tugas(mataKuliahId: idMk, judul: 'Proyek Flutter', tenggat: tenggat),
    );
    await helper1.tutup(); // meniru aplikasi ditutup paksa

    final helper2 = DatabaseHelper(pathDb: pathDb);
    final hasil = await SqliteTugasRepository(helper2).getAllTugas();
    await helper2.tutup();

    expect(hasil, hasLength(1));
    expect(hasil.first.judul, 'Proyek Flutter');
    expect(hasil.first.namaMataKuliah, 'PPB');
  });

  test('mata kuliah yang masih punya tugas tidak boleh dihapus', () async {
    final helper = DatabaseHelper(pathDb: pathDb);
    final repo = SqliteTugasRepository(helper);
    final idMk = await repo.insertMatkul(const MataKuliah(nama: 'Basis Data'));
    await repo.insertTugas(
      Tugas(mataKuliahId: idMk, judul: 'ERD', tenggat: tenggat),
    );

    await expectLater(
      () => repo.deleteMatkul(idMk),
      throwsA(isA<MataKuliahMasihDipakaiException>()),
    );
    expect(await repo.getAllMatkul(), hasLength(1));
    await helper.tutup();
  });

  test('CRUD tugas dan mata kuliah berjalan melalui SQLite', () async {
    final helper = DatabaseHelper(pathDb: pathDb);
    final repo = SqliteTugasRepository(helper);

    final idMk = await repo.insertMatkul(
      const MataKuliah(nama: 'Pemrograman Mobile'),
    );
    expect((await repo.getAllMatkul()).single.nama, 'Pemrograman Mobile');

    await repo.updateMatkul(
      MataKuliah(id: idMk, nama: 'Pemrograman Mobile Lanjut'),
    );
    expect(
      (await repo.getAllMatkul()).single.nama,
      'Pemrograman Mobile Lanjut',
    );

    final idTugas = await repo.insertTugas(
      Tugas(mataKuliahId: idMk, judul: 'Tugas awal', tenggat: tenggat),
    );
    expect((await repo.getAllTugas()).single.judul, 'Tugas awal');

    await repo.updateTugas(
      Tugas(
        id: idTugas,
        mataKuliahId: idMk,
        judul: 'Tugas diperbarui',
        deskripsi: 'Deskripsi baru',
        tenggat: tenggat,
        status: StatusTugas.selesai,
      ),
    );
    final hasilUbah = (await repo.getAllTugas()).single;
    expect(hasilUbah.judul, 'Tugas diperbarui');
    expect(hasilUbah.status, StatusTugas.selesai);

    await repo.deleteTugas(idTugas);
    expect(await repo.getAllTugas(), isEmpty);
    await repo.deleteMatkul(idMk);
    expect(await repo.getAllMatkul(), isEmpty);
    await helper.tutup();
  });

  test('foreign key menolak tugas untuk mata kuliah yang tidak ada', () async {
    final helper = DatabaseHelper(pathDb: pathDb);
    final repo = SqliteTugasRepository(helper);

    await expectLater(
      () => repo.insertTugas(
        Tugas(mataKuliahId: 999, judul: 'Yatim', tenggat: tenggat),
      ),
      throwsA(isA<DatabaseException>()),
    );
    await helper.tutup();
  });
}
