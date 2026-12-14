import 'package:flutter/material.dart';

class MataKuliahPage extends StatefulWidget {
  const MataKuliahPage({super.key});

  @override
  State<MataKuliahPage> createState() => _MataKuliahPageState();
}

class _MataKuliahPageState extends State<MataKuliahPage> {
  final List<String> mataKuliah = [
    'Pemrograman Mobile',
    'Basis Data',
    'Interoperabilitas',
    'Rekayasa Perangkat Lunak',
  ];

  void tambahMataKuliah() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tambah Mata Kuliah'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'Nama mata kuliah',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              final nama = controller.text.trim();
              if (nama.isNotEmpty) {
                setState(() => mataKuliah.add(nama));
              }
              controller.dispose();
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mata Kuliah',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: mataKuliah.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    Theme.of(context).colorScheme.primaryContainer,
                child: const Icon(Icons.book_outlined),
              ),
              title: Text(
                mataKuliah[index],
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              trailing: const Icon(Icons.chevron_right),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: tambahMataKuliah,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
