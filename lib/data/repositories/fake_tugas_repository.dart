import '../models/mata_kuliah.dart';
import '../models/tugas.dart';
import 'tugas_repository.dart';

class FakeTugasRepository implements TugasRepository {
  final List<MataKuliah> _matkul = [];
  final List<Tugas> _tugas = [];
  int _idMatkul = 0;
  int _idTugas = 0;

  Tugas _denganNama(Tugas t) {
    final cocok = _matkul.where((m) => m.id == t.mataKuliahId);
    return t.copyWith(namaMataKuliah: cocok.isEmpty ? null : cocok.first.nama);
  }

  @override
  Future<List<Tugas>> getAllTugas() async =>
      _tugas.map(_denganNama).toList()
        ..sort((a, b) => a.tenggat.compareTo(b.tenggat));

  @override
  Future<List<Tugas>> getTugasByMatkul(int mataKuliahId) async =>
      (await getAllTugas())
          .where((t) => t.mataKuliahId == mataKuliahId)
          .toList();

  @override
  Future<int> insertTugas(Tugas tugas) async {
    if (!_matkul.any((m) => m.id == tugas.mataKuliahId)) {
      throw StateError('Mata kuliah ${tugas.mataKuliahId} tidak ada (FK)');
    }
    final id = ++_idTugas;
    _tugas.add(tugas.copyWith(id: id));
    return id;
  }

  @override
  Future<void> updateTugas(Tugas tugas) async {
    final i = _tugas.indexWhere((t) => t.id == tugas.id);
    if (i == -1) throw StateError('Tugas ${tugas.id} tidak ditemukan');
    _tugas[i] = tugas;
  }

  @override
  Future<void> deleteTugas(int id) async =>
      _tugas.removeWhere((t) => t.id == id);

  @override
  Future<List<MataKuliah>> getAllMatkul() async =>
      List.of(_matkul)..sort((a, b) => a.nama.compareTo(b.nama));

  @override
  Future<int> insertMatkul(MataKuliah matkul) async {
    final id = ++_idMatkul;
    _matkul.add(matkul.copyWith(id: id));
    return id;
  }

  @override
  Future<void> updateMatkul(MataKuliah matkul) async {
    final i = _matkul.indexWhere((m) => m.id == matkul.id);
    if (i == -1) throw StateError('Mata kuliah ${matkul.id} tidak ditemukan');
    _matkul[i] = matkul;
  }

  @override
  Future<void> deleteMatkul(int id) async {
    final jumlah = _tugas.where((t) => t.mataKuliahId == id).length;
    if (jumlah > 0) throw MataKuliahMasihDipakaiException(jumlah);
    _matkul.removeWhere((m) => m.id == id);
  }
}
