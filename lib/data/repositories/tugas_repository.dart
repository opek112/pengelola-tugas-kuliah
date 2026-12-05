import '../models/mata_kuliah.dart';
import '../models/tugas.dart';

class MataKuliahMasihDipakaiException implements Exception {
  MataKuliahMasihDipakaiException(this.jumlahTugas);

  final int jumlahTugas;

  @override
  String toString() =>
      'Mata kuliah masih memiliki $jumlahTugas tugas. '
      'Hapus atau pindahkan tugasnya terlebih dahulu.';
}

/// KONTRAK antara lapisan data dan ViewModel.
abstract class TugasRepository {
  Future<List<Tugas>> getAllTugas();
  Future<List<Tugas>> getTugasByMatkul(int mataKuliahId);
  Future<int> insertTugas(Tugas tugas);
  Future<void> updateTugas(Tugas tugas);
  Future<void> deleteTugas(int id);

  Future<List<MataKuliah>> getAllMatkul();
  Future<int> insertMatkul(MataKuliah matkul);
  Future<void> updateMatkul(MataKuliah matkul);

  /// Melempar [MataKuliahMasihDipakaiException] bila masih punya tugas.
  Future<void> deleteMatkul(int id);
}
