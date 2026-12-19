import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/tugas_view_model.dart';
import 'tugas_list_page.dart';
import 'tugas_form_page.dart';
import 'mata_kuliah_page.dart';
import 'ringkasan_page.dart';

class BerandaPage extends StatelessWidget {
  const BerandaPage({super.key});

  Widget menuCard(
    BuildContext context,
    String judul,
    String deskripsi,
    IconData ikon,
    Widget halaman,
  ) {
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.all(14),
        leading: CircleAvatar(radius: 25, child: Icon(ikon)),
        title: Text(judul, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(deskripsi),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => halaman));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Manager',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.notifications_none),
          ),
        ],
      ),
      body: Consumer<TugasViewModel>(
        builder: (context, vm, _) => ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Halo, Mahasiswa!',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Atur tugas kuliahmu dan selesaikan '
                    'setiap pekerjaan tepat waktu.',
                  ),
                  const SizedBox(height: 18),
                  FilledButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const TugasFormPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Tambah Tugas'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _angkaRingkas('Total', vm.jumlahTugas, Colors.blue),
                    _angkaRingkas('Selesai', vm.jumlahSelesai, Colors.green),
                    _angkaRingkas(
                      'Belum',
                      vm.jumlahBelumSelesai,
                      Colors.orange,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Menu Utama',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            menuCard(
              context,
              'Daftar Tugas',
              'Lihat dan kelola seluruh tugas kuliah',
              Icons.assignment_outlined,
              const TugasListPage(),
            ),
            menuCard(
              context,
              'Mata Kuliah',
              'Kelola daftar mata kuliah',
              Icons.book_outlined,
              const MataKuliahPage(),
            ),
            menuCard(
              context,
              'Ringkasan',
              'Lihat statistik penyelesaian tugas',
              Icons.analytics_outlined,
              const RingkasanPage(),
            ),
            const SizedBox(height: 20),
            const Text(
              'Tetap produktif dan selesaikan tugasmu!',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _angkaRingkas(String label, int jumlah, Color warna) => Column(
    children: [
      Text(
        '$jumlah',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.bold,
          color: warna,
        ),
      ),
      Text(label),
    ],
  );
}
