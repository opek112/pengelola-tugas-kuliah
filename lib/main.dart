import 'package:flutter/material.dart';

import 'app.dart';
import 'data/data_contoh.dart';
import 'data/database_helper.dart';
import 'data/repositories/fake_tugas_repository.dart';
import 'data/repositories/sqlite_tugas_repository.dart';
import 'data/repositories/tugas_repository.dart';

/// true  = data di memori (cepat, bisa jalan di Chrome, TIDAK tersimpan permanen)
/// false = SQLite sungguhan (jalankan di emulator Android / HP, bukan Chrome)
/// Wajib false untuk versi yang dikumpulkan.
const bool pakaiRepositoryPalsu = false;

/// Isi data contoh fiktif saat database masih kosong.
const bool isiDataContoh = true;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final TugasRepository repo = pakaiRepositoryPalsu
      ? FakeTugasRepository()
      : SqliteTugasRepository(DatabaseHelper.instance);

  if (isiDataContoh) await isiDataContohJikaKosong(repo);

  runApp(PengelolaTugasApp(repository: repo));
}
