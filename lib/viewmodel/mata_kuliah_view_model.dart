
import 'package:flutter/foundation.dart';

import '../data/models/mata_kuliah.dart';
import '../data/repositories/tugas_repository.dart';
import 'view_state.dart';

/// Mengatur state dan operasi CRUD untuk data mata kuliah.
class MataKuliahViewModel extends ChangeNotifier {
  MataKuliahViewModel(this._repository);

  final TugasRepository _repository;

  ViewState<List<MataKuliah>> _state =
      ViewState.initial(const <MataKuliah>[]);

  ViewState<List<MataKuliah>> get state => _state;
  String? get errorMessage => _state.message;
  List<MataKuliah> get mataKuliah => _state.data;
  int get jumlahMataKuliah => _state.data.length;

  Future<void> muatMataKuliah() async {
    _ubahState(ViewState.loading(_state.data));

    try {
      final daftar = await _repository.getAllMatkul();
      _ubahState(_buatState(daftar));
    } catch (error) {
      _ubahState(ViewState.error(_state.data, _pesanError(error)));
    }
  }

  /// Menambahkan mata kuliah dan mengembalikan ID baru jika berhasil.
  Future<int?> tambahMataKuliah(MataKuliah mataKuliah) async {
    int? idBaru;
    final berhasil = await _jalankanMutasi(() async {
      idBaru = await _repository.insertMatkul(mataKuliah);
    });
    return berhasil ? idBaru : null;
  }

  Future<bool> ubahMataKuliah(MataKuliah mataKuliah) {
    return _jalankanMutasi(
      () => _repository.updateMatkul(mataKuliah),
    );
  }

  /// Penghapusan akan gagal bila mata kuliah masih memiliki tugas.
  Future<bool> hapusMataKuliah(int id) {
    return _jalankanMutasi(() => _repository.deleteMatkul(id));
  }

  Future<bool> _jalankanMutasi(Future<void> Function() tindakan) async {
    final dataSebelumnya = _state.data;
    _ubahState(ViewState.loading(dataSebelumnya));

    try {
      await tindakan();
      final daftarTerbaru = await _repository.getAllMatkul();
      _ubahState(_buatState(daftarTerbaru));
      return true;
    } catch (error) {
      _ubahState(ViewState.error(dataSebelumnya, _pesanError(error)));
      return false;
    }
  }

  ViewState<List<MataKuliah>> _buatState(List<MataKuliah> daftar) {
    final data = List<MataKuliah>.unmodifiable(daftar);
    if (data.isEmpty) return ViewState.empty(data);
    return ViewState.success(data);
  }

  void _ubahState(ViewState<List<MataKuliah>> stateBaru) {
    _state = stateBaru;
    notifyListeners();
  }

  String _pesanError(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}