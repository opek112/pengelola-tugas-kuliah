/// Data induk. Satu mata kuliah memiliki banyak tugas.
class MataKuliah {
  const MataKuliah({this.id, required this.nama, this.dosen});

  final int? id;
  final String nama;
  final String? dosen;

  Map<String, Object?> toMap() => {'id': id, 'nama': nama, 'dosen': dosen};

  factory MataKuliah.fromMap(Map<String, Object?> map) => MataKuliah(
    id: map['id'] as int?,
    nama: map['nama'] as String,
    dosen: map['dosen'] as String?,
  );

  MataKuliah copyWith({int? id, String? nama, String? dosen}) => MataKuliah(
    id: id ?? this.id,
    nama: nama ?? this.nama,
    dosen: dosen ?? this.dosen,
  );
}
