// TES (aturan bisnis) - Anggota 2
import 'package:flutter_test/flutter_test.dart';
import 'package:pengelola_tugas/data/models/tugas.dart';
import 'package:pengelola_tugas/viewmodel/aturan_tugas.dart';

void main() {
  final sekarang = DateTime(2026, 12, 5, 12, 0);

  Tugas buat({
    required DateTime tenggat,
    StatusTugas status = StatusTugas.belum,
  }) =>
      Tugas(mataKuliahId: 1, judul: 'Contoh', tenggat: tenggat, status: status);

  group('AturanTugas.isTerlambat', () {
    test('tenggat kemarin dan belum selesai -> terlambat', () {
      final t = buat(tenggat: DateTime(2026, 12, 4, 23, 59));
      expect(AturanTugas.isTerlambat(t, sekarang: sekarang), isTrue);
    });

    test('tenggat kemarin tetapi sudah selesai -> tidak terlambat', () {
      final t = buat(
        tenggat: DateTime(2026, 12, 4, 23, 59),
        status: StatusTugas.selesai,
      );
      expect(AturanTugas.isTerlambat(t, sekarang: sekarang), isFalse);
    });

    test('tenggat hari ini -> belum terlambat (dibandingkan per tanggal)', () {
      final t = buat(tenggat: DateTime(2026, 12, 5, 8, 0));
      expect(AturanTugas.isTerlambat(t, sekarang: sekarang), isFalse);
    });

    test('tenggat besok -> tidak terlambat', () {
      final t = buat(tenggat: DateTime(2026, 12, 6, 23, 59));
      expect(AturanTugas.isTerlambat(t, sekarang: sekarang), isFalse);
    });
  });

  test('daftarTerlambat hanya mengambil tugas yang terlambat', () {
    final daftar = [
      buat(tenggat: DateTime(2026, 12, 1)),
      buat(tenggat: DateTime(2026, 12, 1), status: StatusTugas.selesai),
      buat(tenggat: DateTime(2026, 12, 20)),
    ];
    final hasil = AturanTugas.daftarTerlambat(daftar, sekarang: sekarang);
    expect(hasil, hasLength(1));
  });
}
