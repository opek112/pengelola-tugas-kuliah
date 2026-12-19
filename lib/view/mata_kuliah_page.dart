import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/mata_kuliah.dart';
import '../viewmodel/mata_kuliah_view_model.dart';

class MataKuliahPage extends StatelessWidget {
  const MataKuliahPage({super.key});

  Future<void> _form(BuildContext context, [MataKuliah? item]) async {
    final nama = TextEditingController(text: item?.nama ?? '');
    final dosen = TextEditingController(text: item?.dosen ?? '');
    final key = GlobalKey<FormState>();
    final data = await showDialog<MataKuliah>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(item == null ? 'Tambah Mata Kuliah' : 'Edit Mata Kuliah'),
        content: Form(
          key: key,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: nama,
                decoration: const InputDecoration(
                  labelText: 'Nama mata kuliah',
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Nama wajib diisi' : null,
              ),
              TextField(
                controller: dosen,
                decoration: const InputDecoration(
                  labelText: 'Nama dosen (opsional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate())
                Navigator.pop(
                  ctx,
                  MataKuliah(
                    id: item?.id,
                    nama: nama.text.trim(),
                    dosen: dosen.text.trim().isEmpty ? null : dosen.text.trim(),
                  ),
                );
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    nama.dispose();
    dosen.dispose();
    if (data == null || !context.mounted) return;
    final vm = context.read<MataKuliahViewModel>();
    final ok = item == null
        ? await vm.tambahMataKuliah(data) != null
        : await vm.ubahMataKuliah(data);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok ? 'Mata kuliah tersimpan.' : vm.errorMessage ?? 'Gagal menyimpan.',
        ),
      ),
    );
  }

  Future<void> _hapus(BuildContext context, MataKuliah item) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus mata kuliah?'),
        content: Text(
          'Hapus ${item.nama}? Mata kuliah yang masih memiliki tugas tidak dapat dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    final vm = context.read<MataKuliahViewModel>();
    final ok = await vm.hapusMataKuliah(item.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          ok
              ? 'Mata kuliah dihapus.'
              : vm.errorMessage ?? 'Mata kuliah tidak dapat dihapus.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MataKuliahViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mata Kuliah'),
        actions: [
          IconButton(
            onPressed: vm.muatMataKuliah,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: vm.state.isLoading && vm.mataKuliah.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : vm.state.hasError && vm.mataKuliah.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(vm.errorMessage ?? 'Gagal memuat data'),
                  ElevatedButton(
                    onPressed: vm.muatMataKuliah,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          : vm.mataKuliah.isEmpty
          ? const Center(
              child: Text('Belum ada mata kuliah. Tekan tombol Tambah.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: vm.mataKuliah.length,
              itemBuilder: (_, i) {
                final item = vm.mataKuliah[i];
                return Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.book_outlined),
                    ),
                    title: Text(item.nama),
                    subtitle: item.dosen == null ? null : Text(item.dosen!),
                    trailing: PopupMenuButton<String>(
                      onSelected: (v) {
                        if (v == 'edit') _form(context, item);
                        if (v == 'hapus') _hapus(context, item);
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(value: 'edit', child: Text('Edit')),
                        PopupMenuItem(value: 'hapus', child: Text('Hapus')),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _form(context),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
