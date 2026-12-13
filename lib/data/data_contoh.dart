import 'models/mata_kuliah.dart';
import 'models/tugas.dart';
import 'repositories/tugas_repository.dart';

/// Mengisi data contoh FIKTIF untuk demo, hanya bila belum ada mata kuliah.
Future<void> isiDataContohJikaKosong(TugasRepository repo) async {
  if ((await repo.getAllMatkul()).isNotEmpty) return;

  final idPpb = await repo.insertMatkul(
    const MataKuliah(
      nama: 'Pemrograman Perangkat Bergerak',
      dosen: 'Dosen Contoh A',
    ),
  );
  final idBasdat = await repo.insertMatkul(
    const MataKuliah(nama: 'Basis Data Lanjut', dosen: 'Dosen Contoh B'),
  );

  final sekarang = DateTime.now();
  DateTime hari(int tambah) {
    final d = sekarang.add(Duration(days: tambah));
    return DateTime(d.year, d.month, d.day, 23, 59);
  }

  await repo.insertTugas(
    Tugas(
      mataKuliahId: idPpb,
      judul: 'Proyek Flutter Offline',
      deskripsi: 'Aplikasi pengelola tugas kuliah',
      tenggat: hari(7),
    ),
  );
  await repo.insertTugas(
    Tugas(
      mataKuliahId: idPpb,
      judul: 'Laporan Praktikum Modul 5',
      tenggat: hari(-2),
    ),
  );
  await repo.insertTugas(
    Tugas(
      mataKuliahId: idBasdat,
      judul: 'Latihan Transaksi MySQL',
      tenggat: hari(3),
    ),
  );
  await repo.insertTugas(
    Tugas(
      mataKuliahId: idBasdat,
      judul: 'Rancang ERD Studi Kasus',
      tenggat: hari(-5),
      status: StatusTugas.selesai,
    ),
  );
}
