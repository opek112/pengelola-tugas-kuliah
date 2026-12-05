enum StatusTugas { belum, selesai }

/// Data anak. Setiap tugas wajib terhubung ke satu mata kuliah (foreign key).
class Tugas {
  const Tugas({
    this.id,
    required this.mataKuliahId,
    required this.judul,
    this.deskripsi,
    required this.tenggat,
    this.status = StatusTugas.belum,
    this.namaMataKuliah,
  });

  final int? id;
  final int mataKuliahId;
  final String judul;
  final String? deskripsi;
  final DateTime tenggat;
  final StatusTugas status;

  /// Hanya terisi saat dibaca dari JOIN. Tidak disimpan ke tabel `tugas`.
  final String? namaMataKuliah;

  /// Tenggat disimpan sebagai milidetik sejak epoch, status sebagai teks.
  Map<String, Object?> toMap() => {
    'id': id,
    'mata_kuliah_id': mataKuliahId,
    'judul': judul,
    'deskripsi': deskripsi,
    'tenggat': tenggat.millisecondsSinceEpoch,
    'status': status.name,
  };

  factory Tugas.fromMap(Map<String, Object?> map) => Tugas(
    id: map['id'] as int?,
    mataKuliahId: map['mata_kuliah_id'] as int,
    judul: map['judul'] as String,
    deskripsi: map['deskripsi'] as String?,
    tenggat: DateTime.fromMillisecondsSinceEpoch(map['tenggat'] as int),
    status: StatusTugas.values.byName(map['status'] as String),
    namaMataKuliah: map['nama_mata_kuliah'] as String?,
  );

  Tugas copyWith({
    int? id,
    int? mataKuliahId,
    String? judul,
    String? deskripsi,
    DateTime? tenggat,
    StatusTugas? status,
    String? namaMataKuliah,
  }) => Tugas(
    id: id ?? this.id,
    mataKuliahId: mataKuliahId ?? this.mataKuliahId,
    judul: judul ?? this.judul,
    deskripsi: deskripsi ?? this.deskripsi,
    tenggat: tenggat ?? this.tenggat,
    status: status ?? this.status,
    namaMataKuliah: namaMataKuliah ?? this.namaMataKuliah,
  );
}
