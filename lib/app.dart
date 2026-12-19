import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'data/repositories/tugas_repository.dart';
import 'view/beranda_page.dart' as beranda;
import 'view/mata_kuliah_page.dart' as mata_kuliah;
import 'view/tugas_list_page.dart';
import 'viewmodel/mata_kuliah_view_model.dart';
import 'viewmodel/tugas_view_model.dart';

class PengelolaTugasApp extends StatelessWidget {
  const PengelolaTugasApp({super.key, required this.repository});

  final TugasRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<TugasViewModel>(
          create: (_) => TugasViewModel(repository)..muatTugas(),
        ),
        ChangeNotifierProvider<MataKuliahViewModel>(
          create: (_) => MataKuliahViewModel(repository)..muatMataKuliah(),
        ),
      ],
      child: MaterialApp(
        title: 'Pengelola Tugas Kuliah',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          useMaterial3: true,
        ),
        routes: {
          '/tugas': (_) => const TugasListPage(),
          '/mata-kuliah': (_) => const mata_kuliah.MataKuliahPage(),
        },
        home: const beranda.BerandaPage(),
      ),
    );
  }
}
