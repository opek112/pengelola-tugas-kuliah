
import '../data/models/tugas.dart';

/// Aturan bisnis untuk menentukan tugas yang sudah melewati tenggat.
class AturanTugas {
  /// Tugas terlambat jika tenggatnya sebelum hari ini dan belum selesai.
  ///
  /// Perbandingan dilakukan berdasarkan tanggal, bukan jam, karena tenggat
  /// pada aplikasi ini diperlakukan sebagai tanggal pengumpulan tugas.
  /// Parameter [sekarang] dapat diisi saat pengujian agar hasilnya konsisten.
  static bool isTerlambat(Tugas tugas, {DateTime? sekarang}) {
    if (tugas.status == StatusTugas.selesai) {
      return false;
    }

    final hariIni = _tanggalSaja(sekarang ?? DateTime.now());
    final tanggalTenggat = _tanggalSaja(tugas.tenggat);

    return tanggalTenggat.isBefore(hariIni);
  }

  /// Mengambil seluruh tugas yang terlambat dari daftar yang diberikan.
  static List<Tugas> daftarTerlambat(
    Iterable<Tugas> daftar, {
    DateTime? sekarang,
  }) {
    return daftar
        .where((tugas) => isTerlambat(tugas, sekarang: sekarang))
        .toList(growable: false);
  }

  static DateTime _tanggalSaja(DateTime tanggal) =>
      DateTime(tanggal.year, tanggal.month, tanggal.day);
}