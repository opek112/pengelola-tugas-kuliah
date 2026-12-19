import 'package:flutter/foundation.dart';

import '../data/models/tugas.dart';
import '../data/repositories/tugas_repository.dart';
import 'aturan_tugas.dart';
import 'view_state.dart';

/// Mengatur state, filter, dan tindakan pengguna untuk data tugas.
///
/// ViewModel hanya berkomunikasi dengan TugasRepository.
/// Semua query dan akses SQLite tetap berada di lapisan data.
class TugasViewModel extends ChangeNotifier {
  TugasViewModel(this._repository);

  final TugasRepository _repository;

  ViewState<List<Tugas>> _state =
      ViewState.initial(const <Tugas>[]);

  int? _filterMataKuliahId;
  StatusTugas? _filterStatus;
  String _searchQuery = '';
  bool _filterTerlambat = false;

  ViewState<List<Tugas>> get state => _state;
  String? get errorMessage => _state.message;

  /// Semua tugas yang berhasil dimuat dari repository.
  List<Tugas> get semuaTugas => _state.data;

  /// Daftar yang siap ditampilkan setelah filter dan pencarian diterapkan.
  List<Tugas> get tugasTampil {
    final kataKunci = _searchQuery.trim().toLowerCase();

    return _state.data.where((tugas) {
      if (_filterMataKuliahId != null &&
          tugas.mataKuliahId != _filterMataKuliahId) {
        return false;
      }

      if (_filterStatus != null && tugas.status != _filterStatus) {
        return false;
      }

      if (_filterTerlambat && !AturanTugas.isTerlambat(tugas)) {
        return false;
      }

      if (kataKunci.isNotEmpty) {
        final judul = tugas.judul.toLowerCase();
        final deskripsi = (tugas.deskripsi ?? '').toLowerCase();
        final namaMataKuliah =
            (tugas.namaMataKuliah ?? '').toLowerCase();

        final cocok = judul.contains(kataKunci) ||
            deskripsi.contains(kataKunci) ||
            namaMataKuliah.contains(kataKunci);

        if (!cocok) return false;
      }

      return true;
    }).toList(growable: false);
  }

  List<Tugas> get tugasTerlambat =>
      AturanTugas.daftarTerlambat(_state.data);

  int get jumlahTugas => _state.data.length;

  int get jumlahSelesai => _state.data
      .where((tugas) => tugas.status == StatusTugas.selesai)
      .length;

  int get jumlahBelumSelesai => _state.data
      .where((tugas) => tugas.status == StatusTugas.belum)
      .length;

  int get jumlahTerlambat => tugasTerlambat.length;

  int? get filterMataKuliahId => _filterMataKuliahId;
  StatusTugas? get filterStatus => _filterStatus;
  String get searchQuery => _searchQuery;
  bool get filterTerlambat => _filterTerlambat;

  /// Memuat ulang seluruh data tugas dari repository.
  Future<void> muatTugas() async {
    _ubahState(ViewState.loading(_state.data));

    try {
      final daftar = await _repository.getAllTugas();
      _ubahState(_buatState(daftar));
    } catch (error) {
      _ubahState(ViewState.error(_state.data, _pesanError(error)));
    }
  }

  /// Menambahkan tugas dan mengembalikan ID baru jika berhasil.
  Future<int?> tambahTugas(Tugas tugas) async {
    int? idBaru;

    final berhasil = await _jalankanMutasi(() async {
      idBaru = await _repository.insertTugas(tugas);
    });

    return berhasil ? idBaru : null;
  }

  /// Menyimpan perubahan data tugas.
  Future<bool> ubahTugas(Tugas tugas) {
    return _jalankanMutasi(
      () => _repository.updateTugas(tugas),
    );
  }

  /// Mengubah status tugas menjadi selesai atau belum selesai.
  Future<bool> ubahStatusTugas(
    Tugas tugas,
    StatusTugas status,
  ) {
    return ubahTugas(tugas.copyWith(status: status));
  }

  /// Menghapus tugas berdasarkan ID.
  Future<bool> hapusTugas(int id) {
    return _jalankanMutasi(
      () => _repository.deleteTugas(id),
    );
  }

  void setFilterMataKuliah(int? id) {
    _filterMataKuliahId = id;
    notifyListeners();
  }

  void setFilterStatus(StatusTugas? status) {
    _filterStatus = status;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setFilterTerlambat(bool aktif) {
    _filterTerlambat = aktif;
    notifyListeners();
  }

  void resetFilter() {
    _filterMataKuliahId = null;
    _filterStatus = null;
    _searchQuery = '';
    _filterTerlambat = false;
    notifyListeners();
  }

  Future<bool> _jalankanMutasi(
    Future<void> Function() tindakan,
  ) async {
    final dataSebelumnya = _state.data;

    _ubahState(ViewState.loading(dataSebelumnya));

    try {
      await tindakan();

      final daftarTerbaru = await _repository.getAllTugas();

      _ubahState(_buatState(daftarTerbaru));

      return true;
    } catch (error) {
      _ubahState(
        ViewState.error(dataSebelumnya, _pesanError(error)),
      );

      return false;
    }
  }

  ViewState<List<Tugas>> _buatState(List<Tugas> daftar) {
    final data = List<Tugas>.unmodifiable(daftar);

    if (data.isEmpty) {
      return ViewState.empty(data);
    }

    return ViewState.success(data);
  }

  void _ubahState(ViewState<List<Tugas>> stateBaru) {
    _state = stateBaru;
    notifyListeners();
  }

  String _pesanError(Object error) =>
      error.toString().replaceFirst('Exception: ', '');
}
