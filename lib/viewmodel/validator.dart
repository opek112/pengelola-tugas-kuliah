
/// Kumpulan fungsi untuk memvalidasi input pengguna.
class Validator {
  /// Memeriksa apakah nama mata kuliah sudah diisi.
  static String? validasiNamaMataKuliah(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama mata kuliah wajib diisi.';
    }

    return null;
  }

  /// Memeriksa apakah judul tugas sudah diisi.
  static String? validasiJudulTugas(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Judul tugas wajib diisi.';
    }

    return null;
  }

  /// Memeriksa apakah tanggal tenggat sudah dipilih.
  static String? validasiTenggat(DateTime? value) {
    if (value == null) {
      return 'Tanggal tenggat wajib dipilih.';
    }

    return null;
  }
}