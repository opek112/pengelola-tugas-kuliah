import 'package:flutter/material.dart';

class TugasListPage extends StatefulWidget {
  const TugasListPage({super.key});

  @override
  State<TugasListPage> createState() => _TugasListPageState();
}

class _TugasListPageState extends State<TugasListPage> {
  String filter = 'Semua';
  String keyword = '';

  final List<Map<String, dynamic>> tugas = [
    {
      'judul': 'Membuat laporan praktikum',
      'matkul': 'Pemrograman Mobile',
      'deadline': '15 Desember 2026',
      'status': 'Belum',
    },
    {
      'judul': 'Analisis database',
      'matkul': 'Basis Data',
      'deadline': '17 Desember 2026',
      'status': 'Selesai',
    },
    {
      'judul': 'Mengerjakan tugas API',
      'matkul': 'Interoperabilitas',
      'deadline': '19 Desember 2026',
      'status': 'Belum',
    },
  ];

  Color statusColor(String status) {
    return status == 'Selesai' ? Colors.green : Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final hasil = tugas.where((item) {
      final cocokFilter =
          filter == 'Semua' || item['status'] == filter;
      final cocokKeyword = item['judul']
          .toString()
          .toLowerCase()
          .contains(keyword.toLowerCase());

      return cocokFilter && cocokKeyword;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Daftar Tugas',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              onChanged: (value) {
                setState(() => keyword = value);
              },
              decoration: InputDecoration(
                hintText: 'Cari tugas...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['Semua', 'Belum', 'Selesai'].map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(item),
                      selected: filter == item,
                      onSelected: (_) {
                        setState(() => filter = item);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: hasil.isEmpty
                  ? const Center(
                      child: Text('Tidak ada tugas ditemukan'),
                    )
                  : ListView.builder(
                      itemCount: hasil.length,
                      itemBuilder: (context, index) {
                        final item = hasil[index];

                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(14),
                            title: Text(
                              item['judul'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(item['matkul']),
                                  const SizedBox(height: 5),
                                  Text('Deadline: ${item['deadline']}'),
                                  const SizedBox(height: 8),
                                  Chip(
                                    label: Text(item['status']),
                                    backgroundColor:
                                        statusColor(item['status'])
                                            .withValues(alpha: 0.15),
                                    labelStyle: TextStyle(
                                      color: statusColor(item['status']),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {},
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, '/tugas-form');
        },
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}
