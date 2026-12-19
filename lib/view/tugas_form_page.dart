import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/models/mata_kuliah.dart';
import '../data/models/tugas.dart';
import '../viewmodel/mata_kuliah_view_model.dart';
import '../viewmodel/tugas_view_model.dart';

class TugasFormPage extends StatefulWidget {
  const TugasFormPage({super.key, this.tugas});
  final Tugas? tugas;

  @override
  State<TugasFormPage> createState() => _TugasFormPageState();
}

class _TugasFormPageState extends State<TugasFormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulController;
  late final TextEditingController _deskripsiController;
  int? _mataKuliahId;
  DateTime? _deadline;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    final tugas = widget.tugas;
    _judulController = TextEditingController(text: tugas?.judul ?? '');
    _deskripsiController = TextEditingController(text: tugas?.deskripsi ?? '');
    _mataKuliahId = tugas?.mataKuliahId;
    _deadline = tugas?.tenggat;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _deskripsiController.dispose();
    super.dispose();
  }

  Future<void> _pilihTanggal() async {
    final now = DateTime.now();
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (tanggal != null) setState(() => _deadline = tanggal);
  }

  Future<void> _simpan() async {
    if (!_formKey.currentState!.validate()) return;
    if (_mataKuliahId == null || _deadline == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih mata kuliah dan deadline.')),
      );
      return;
    }

    setState(() => _menyimpan = true);
    final vm = context.read<TugasViewModel>();
    final tugas = Tugas(
      id: widget.tugas?.id,
      mataKuliahId: _mataKuliahId!,
      judul: _judulController.text.trim(),
      deskripsi: _deskripsiController.text.trim().isEmpty
          ? null
          : _deskripsiController.text.trim(),
      tenggat: DateTime(
        _deadline!.year,
        _deadline!.month,
        _deadline!.day,
        23,
        59,
      ),
      status: widget.tugas?.status ?? StatusTugas.belum,
    );

    final berhasil = widget.tugas == null
        ? await vm.tambahTugas(tugas) != null
        : await vm.ubahTugas(tugas);

    if (!mounted) return;
    setState(() => _menyimpan = false);
    if (berhasil) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.tugas == null
                ? 'Tugas berhasil ditambahkan.'
                : 'Tugas berhasil diperbarui.',
          ),
        ),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(vm.errorMessage ?? 'Gagal menyimpan tugas.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final mataKuliahVm = context.watch<MataKuliahViewModel>();
    final daftar = mataKuliahVm.mataKuliah;
    final idValid = daftar.any((m) => m.id == _mataKuliahId);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tugas == null ? 'Tambah Tugas' : 'Edit Tugas'),
      ),
      body: mataKuliahVm.state.isLoading && daftar.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : daftar.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Belum ada mata kuliah. Tambahkan mata kuliah terlebih dahulu.',
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, '/mata-kuliah'),
                      child: const Text('Kelola Mata Kuliah'),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _judulController,
                      decoration: const InputDecoration(
                        labelText: 'Judul Tugas',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.assignment_outlined),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Judul tugas wajib diisi.'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: idValid ? _mataKuliahId : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Mata Kuliah',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.book_outlined),
                      ),
                      items: daftar
                          .map(
                            (MataKuliah m) => DropdownMenuItem<int>(
                              value: m.id,
                              child: Text(m.nama),
                            ),
                          )
                          .toList(),
                      onChanged: (v) => setState(() => _mataKuliahId = v),
                      validator: (v) => v == null ? 'Pilih mata kuliah.' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _deskripsiController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Deskripsi (opsional)',
                        border: OutlineInputBorder(),
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _pilihTanggal,
                      icon: const Icon(Icons.calendar_month),
                      label: Text(
                        _deadline == null
                            ? 'Pilih deadline'
                            : 'Deadline: ${_deadline!.day}/${_deadline!.month}/${_deadline!.year}',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _menyimpan ? null : _simpan,
                      icon: _menyimpan
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save_outlined),
                      label: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Tugas'),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.all(16),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
