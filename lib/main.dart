import 'package:flutter/material.dart';

import 'app.dart';
import 'data/database_helper.dart';
import 'data/repositories/sqlite_tugas_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Android menggunakan SQLite lokal. Tidak ada FakeRepository atau seed dummy.
  final repository = SqliteTugasRepository(DatabaseHelper.instance);
  runApp(PengelolaTugasApp(repository: repository));
}
