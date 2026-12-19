// Tes perubahan state ViewModel - Anggota 2 (memakai repository palsu)
import 'package:flutter_test/flutter_test.dart';
import 'package:pengelola_tugas/data/models/mata_kuliah.dart';
import 'package:pengelola_tugas/data/models/tugas.dart';
import 'package:pengelola_tugas/data/repositories/fake_tugas_repository.dart';
import 'package:pengelola_tugas/viewmodel/tugas_view_model.dart';
import 'package:pengelola_tugas/viewmodel/view_state.dart';

void main() {
  late FakeTugasRepository repo;
  late TugasViewModel vm;
  late int idMk;

  setUp(() async {
    repo = FakeTugasRepository();
    idMk = await repo.insertMatkul(const MataKuliah(nama: 'PPB'));
    vm = TugasViewModel(repo);
  });

  test('state awal initial, lalu empty setelah dimuat tanpa data', () async {
    expect(vm.state.status, ViewStatus.initial);

    await vm.muatTugas();

    expect(vm.state.status, ViewStatus.empty);
    expect(vm.semuaTugas, isEmpty);
  });

  test(
    'setelah tambahTugas, state success dan ringkasan ikut berubah',
    () async {
      await vm.muatTugas();
      var notifikasi = 0;
      vm.addListener(() => notifikasi++);

      final id = await vm.tambahTugas(
        Tugas(
          mataKuliahId: idMk,
          judul: 'Tugas Baru',
          tenggat: DateTime.now().add(const Duration(days: 3)),
        ),
      );

      expect(id, isNotNull);
      expect(vm.state.status, ViewStatus.success);
      expect(vm.tugasTampil, hasLength(1));
      expect(vm.jumlahTugas, 1);
      expect(vm.jumlahBelumSelesai, 1);
      expect(notifikasi, greaterThan(0));
    },
  );

  test('filter terlambat hanya menampilkan tugas yang terlambat', () async {
    await repo.insertTugas(
      Tugas(
        mataKuliahId: idMk,
        judul: 'Sudah lewat',
        tenggat: DateTime.now().subtract(const Duration(days: 2)),
      ),
    );
    await repo.insertTugas(
      Tugas(
        mataKuliahId: idMk,
        judul: 'Masih lama',
        tenggat: DateTime.now().add(const Duration(days: 5)),
      ),
    );
    await vm.muatTugas();

    vm.setFilterTerlambat(true);

    expect(vm.tugasTampil.map((t) => t.judul), ['Sudah lewat']);
    expect(vm.jumlahTerlambat, 1);
  });

  test('menandai tugas selesai menghilangkan status terlambat', () async {
    final id = await repo.insertTugas(
      Tugas(
        mataKuliahId: idMk,
        judul: 'Sudah lewat',
        tenggat: DateTime.now().subtract(const Duration(days: 2)),
      ),
    );
    await vm.muatTugas();
    expect(vm.jumlahTerlambat, 1);

    final tugas = vm.semuaTugas.firstWhere((t) => t.id == id);
    final ok = await vm.ubahStatusTugas(tugas, StatusTugas.selesai);

    expect(ok, isTrue);
    expect(vm.jumlahSelesai, 1);
    expect(vm.jumlahTerlambat, 0);
  });
}
