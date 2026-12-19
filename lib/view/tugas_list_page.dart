import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/tugas.dart';
import '../viewmodel/tugas_view_model.dart';
import 'tugas_form_page.dart';

class TugasListPage extends StatefulWidget {
  const TugasListPage({super.key});
  @override
  State<TugasListPage> createState() => _TugasListPageState();
}

class _TugasListPageState extends State<TugasListPage> {
  final _cariController = TextEditingController();
  String _filter = 'Semua';

  @override
  void dispose() {
    _cariController.dispose();
    super.dispose();
  }

  Future<void> _bukaForm([Tugas? tugas]) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => TugasFormPage(tugas: tugas)),
    );
    if (mounted) context.read<TugasViewModel>().muatTugas();
  }

  Future<void> _hapus(Tugas tugas) async {
    final setuju = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus tugas?'),
        content: Text('Tugas "${tugas.judul}" akan dihapus permanen.'),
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
    if (setuju != true || !mounted) return;
    final ok = await context.read<TugasViewModel>().hapusTugas(tugas.id!);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? 'Tugas dihapus.' : 'Gagal menghapus tugas.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TugasViewModel>();
    final daftar = vm.semuaTugas.where((t) {
      final cocokCari =
          '${t.judul} ${t.deskripsi ?? ''} ${t.namaMataKuliah ?? ''}'
              .toLowerCase()
              .contains(_cariController.text.toLowerCase());
      final cocokFilter =
          _filter == 'Semua' ||
          (_filter == 'Selesai'
              ? t.status == StatusTugas.selesai
              : t.status == StatusTugas.belum);
      return cocokCari && cocokFilter;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          IconButton(onPressed: vm.muatTugas, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _cariController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari judul, deskripsi, mata kuliah...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _cariController.clear();
                    setState(() {});
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: ['Semua', 'Belum', 'Selesai']
                  .map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(f),
                        selected: _filter == f,
                        onSelected: (_) => setState(() => _filter = f),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          Expanded(
            child: vm.state.isLoading && vm.semuaTugas.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : vm.state.hasError && vm.semuaTugas.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(vm.errorMessage ?? 'Gagal memuat tugas'),
                          ElevatedButton(
                            onPressed: vm.muatTugas,
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    ),
                  )
                : daftar.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada tugas. Tekan tombol Tambah Tugas untuk memulai.',
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: vm.muatTugas,
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 90),
                      itemCount: daftar.length,
                      itemBuilder: (context, index) {
                        final tugas = daftar[index];
                        final selesai = tugas.status == StatusTugas.selesai;
                        final terlambat =
                            !selesai &&
                            tugas.tenggat.isBefore(
                              DateTime(
                                DateTime.now().year,
                                DateTime.now().month,
                                DateTime.now().day,
                              ),
                            );
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: Checkbox(
                              value: selesai,
                              onChanged: (v) async {
                                await context
                                    .read<TugasViewModel>()
                                    .ubahStatusTugas(
                                      tugas,
                                      v == true
                                          ? StatusTugas.selesai
                                          : StatusTugas.belum,
                                    );
                              },
                            ),
                            title: Text(
                              tugas.judul,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                decoration: selesai
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    tugas.namaMataKuliah ??
                                        'Mata kuliah tidak tersedia',
                                  ),
                                  if ((tugas.deskripsi ?? '').isNotEmpty)
                                    Text(
                                      tugas.deskripsi!,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  const SizedBox(height: 5),
                                  Text(
                                    'Deadline: ${tugas.tenggat.day}/${tugas.tenggat.month}/${tugas.tenggat.year} · ${terlambat
                                        ? 'Terlambat'
                                        : selesai
                                        ? 'Selesai'
                                        : 'Belum selesai'}',
                                    style: TextStyle(
                                      color: terlambat
                                          ? Colors.red
                                          : selesai
                                          ? Colors.green
                                          : null,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            trailing: PopupMenuButton<String>(
                              onSelected: (value) {
                                if (value == 'edit') _bukaForm(tugas);
                                if (value == 'hapus') _hapus(tugas);
                              },
                              itemBuilder: (_) => const [
                                PopupMenuItem(
                                  value: 'edit',
                                  child: Text('Edit'),
                                ),
                                PopupMenuItem(
                                  value: 'hapus',
                                  child: Text('Hapus'),
                                ),
                              ],
                            ),
                            onTap: () => _bukaForm(tugas),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _bukaForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Tugas'),
      ),
    );
  }
}
