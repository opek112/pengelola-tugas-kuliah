import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../viewmodel/tugas_view_model.dart';

class RingkasanPage extends StatelessWidget {
  const RingkasanPage({super.key});

  Widget _stat(
    BuildContext context,
    String judul,
    int jumlah,
    IconData ikon,
    Color warna,
  ) => Card(
    child: Padding(
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: warna.withValues(alpha: .14),
            child: Icon(ikon, color: warna),
          ),
          const SizedBox(width: 16),
          Expanded(child: Text(judul)),
          Text(
            '$jumlah',
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();
    final total = vm.jumlahTugas;
    final selesai = vm.jumlahSelesai;
    final progress = total == 0 ? 0.0 : selesai / total;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan Tugas'),
        actions: [
          IconButton(onPressed: vm.muatTugas, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: vm.state.isLoading && total == 0
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _stat(
                  context,
                  'Total Tugas',
                  total,
                  Icons.assignment_outlined,
                  Colors.blue,
                ),
                _stat(
                  context,
                  'Tugas Selesai',
                  selesai,
                  Icons.check_circle_outline,
                  Colors.green,
                ),
                _stat(
                  context,
                  'Belum Selesai',
                  vm.jumlahBelumSelesai,
                  Icons.pending_actions,
                  Colors.orange,
                ),
                _stat(
                  context,
                  'Tugas Terlambat',
                  vm.jumlahTerlambat,
                  Icons.warning_amber,
                  Colors.red,
                ),
                const SizedBox(height: 18),
                const Text(
                  'Progress Penyelesaian',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Penyelesaian tugas'),
                            Text(
                              '${(progress * 100).round()}%',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        LinearProgressIndicator(
                          value: progress,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        const SizedBox(height: 12),
                        Text('$selesai dari $total tugas telah diselesaikan.'),
                      ],
                    ),
                  ),
                ),
                if (vm.state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      vm.errorMessage ?? 'Gagal memuat ringkasan',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
              ],
            ),
    );
  }
}
