import 'package:flutter/material.dart';

class RingkasanPage extends StatelessWidget {
  const RingkasanPage({super.key});

  Widget statistik(
    BuildContext context,
    String judul,
    String jumlah,
    IconData ikon,
    Color warna,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 25,
              backgroundColor: warna.withValues(alpha: 0.15),
              child: Icon(ikon, color: warna),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(judul),
                  const SizedBox(height: 5),
                  Text(
                    jumlah,
                    style: Theme.of(context).textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ringkasan Tugas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          statistik(
            context, 'Total Tugas', '12',
            Icons.assignment_outlined, Colors.blue,
          ),
          statistik(
            context, 'Tugas Selesai', '7',
            Icons.check_circle_outline, Colors.green,
          ),
          statistik(
            context, 'Belum Selesai', '4',
            Icons.pending_actions, Colors.orange,
          ),
          statistik(
            context, 'Tugas Terlambat', '1',
            Icons.warning_amber, Colors.red,
          ),
          const SizedBox(height: 20),
          const Text(
            'Progress Penyelesaian',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Penyelesaian tugas'),
                      Text(
                        '58%',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const LinearProgressIndicator(
                    value: 7 / 12,
                    minHeight: 10,
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    '7 dari 12 tugas telah diselesaikan.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
