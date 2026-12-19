# Pengelola Tugas Kuliah (Flutter Offline)

Tugas Kelompok **Pemrograman Perangkat Bergerak**, Politeknik Negeri Banyuwangi.
Produk pilihan: **B. Pengelola Tugas Kuliah**.
Seluruh fitur berjalan **offline** dan dapat digunakan dalam mode pesawat.

| | |
|---|---|
| Kelas | 2c Trpl |
| Kelompok | 2 |
| Daftar anggota | [ANGGOTA.md](ANGGOTA.md) |

---

## 1. Masalah yang Diselesaikan

Mahasiswa mengerjakan tugas dari banyak mata kuliah sekaligus dan sering lupa tenggatnya.
Aplikasi ini membantu mencatat mata kuliah dan tugas, menampilkan tugas per mata kuliah atau
per status, serta menandai tugas yang **sudah melewati tenggat tetapi belum selesai**.

## 2. Fitur

- Kelola **mata kuliah**: tambah, lihat, ubah, hapus.
- Kelola **tugas**: tambah, lihat, ubah, hapus, dan tandai selesai.
- Tampilan tugas dapat difilter per **mata kuliah** dan **status** (semua, belum selesai, selesai, terlambat).
- Pencarian tugas berdasarkan judul.
- **Aturan khusus produk:** tugas dengan tenggat yang sudah lewat dan status belum selesai ditandai **Terlambat**.
- Halaman **ringkasan**: total tugas, belum selesai, selesai, dan terlambat.
- Validasi input dengan pesan kesalahan yang jelas, dan **konfirmasi sebelum menghapus**.
- Kondisi **memuat, kosong, berhasil, dan gagal** ditangani di setiap daftar.
- Data tersimpan permanen di SQLite dan tetap ada setelah aplikasi ditutup paksa.

## 3. Teknologi

| Kebutuhan | Yang dipakai |
|---|---|
| Framework | Flutter (Dart) |
| Arsitektur | MVVM berlapis (View, ViewModel, Repository, SQLite) |
| State management | Provider (`ChangeNotifier`) |
| Penyimpanan lokal | SQLite melalui `sqflite` |
| Tes | `flutter_test`, `sqflite_common_ffi` (SQLite di `flutter test`) |

## 4. Cara Menjalankan

Prasyarat: Flutter SDK terpasang (cek dengan `flutter doctor`) dan emulator Android atau HP Android.

```bash
git clone [isi url repository]
cd pengelola_tugas
flutter pub get
flutter run
```

Catatan penting:

- Jalankan di **emulator Android atau HP**. `sqflite` tidak mendukung Chrome/web, jadi penyimpanan
  SQLite tidak dapat diuji di Chrome.
- Pastikan di `lib/main.dart` nilainya `const bool pakaiRepositoryPalsu = false;`
  agar aplikasi memakai SQLite sungguhan. Bila `true`, data hanya disimpan di memori
  (untuk pengembangan) dan hilang saat aplikasi ditutup.
- Data contoh fiktif diisi otomatis saat database masih kosong (`isiDataContoh = true`).

## 5. Cara Menjalankan Tes

```bash
flutter test
```

| File tes | Yang diuji |
|---|---|
| `test/business_rule_test.dart` | Aturan bisnis: tugas terlambat jika tenggat lewat dan belum selesai |
| `test/repository_test.dart` | SQLite: data tetap ada setelah database ditutup dan dibuka lagi, mata kuliah bertugas tidak bisa dihapus, foreign key menolak data yatim |
| `test/tugas_view_model_test.dart` | Perubahan state ViewModel (daftar dan ringkasan) setelah data berubah |

> **Windows:** bila `repository_test.dart` gagal karena `sqlite3.dll` tidak ditemukan, unduh
> `sqlite3.dll` dari sqlite.org dan letakkan di root proyek.

## 6. Arsitektur

Aplikasi memakai **MVVM berlapis** dengan pembagian tanggung jawab sebagai berikut.

| Lapisan | Folder | Tanggung jawab |
|---|---|---|
| View | `lib/view/` | Menampilkan state dan meneruskan tindakan pengguna. Tidak berisi query. |
| ViewModel | `lib/viewmodel/` | Menyimpan state, filter, pencarian, validasi, dan aturan bisnis. Tidak mengenal widget maupun SQL. |
| Repository | `lib/data/repositories/` | Kontrak `TugasRepository` dan implementasinya. Satu-satunya tempat query SQL. |
| Akses SQLite | `lib/data/database_helper.dart` | Membuka database, membuat tabel, dan menyalakan foreign key. |
| Model | `lib/data/models/` | `MataKuliah` dan `Tugas`. |

### Struktur folder

```
lib/
  main.dart                  titik masuk, memilih repository
  app.dart                   MultiProvider dan MaterialApp
  data/
    database_helper.dart
    data_contoh.dart         data contoh fiktif untuk demo
    models/
      mata_kuliah.dart
      tugas.dart
    repositories/
      tugas_repository.dart          kontrak
      sqlite_tugas_repository.dart   implementasi SQLite
      fake_tugas_repository.dart     implementasi di memori (pengembangan dan tes)
  viewmodel/
    view_state.dart
    aturan_tugas.dart
    validator.dart
    tugas_view_model.dart
    mata_kuliah_view_model.dart
  view/
    beranda_page.dart
    tugas_list_page.dart
    tugas_form_page.dart
    mata_kuliah_page.dart
    ringkasan_page.dart
    widgets/
      state_body.dart
      konfirmasi_dialog.dart
test/
  business_rule_test.dart
  repository_test.dart
  tugas_view_model_test.dart
```

### Diagram alur: tombol Simpan sampai daftar diperbarui

```mermaid
sequenceDiagram
  participant V as View (TugasFormPage)
  participant VM as TugasViewModel
  participant R as SqliteTugasRepository
  participant DB as SQLite
  V->>VM: tambah(tugas) saat tombol Simpan ditekan
  VM->>R: insertTugas(tugas)
  R->>DB: INSERT INTO tugas ...
  DB-->>R: id baru
  R-->>VM: selesai
  VM->>R: getAllTugas()
  R-->>VM: daftar terbaru
  VM-->>V: notifyListeners(), daftar dan ringkasan dibangun ulang
```

Penjelasan singkat: setelah data tersimpan, ViewModel memuat ulang seluruh tugas dari Repository,
memperbarui state (`berhasil` atau `kosong`), lalu memanggil `notifyListeners()`. Widget yang
memantau ViewModel melalui Provider otomatis dibangun ulang, sehingga daftar dan ringkasan
langsung menampilkan data terbaru.

## 7. Skema Database

```mermaid
erDiagram
  mata_kuliah ||--o{ tugas : memiliki
  mata_kuliah {
    INTEGER id PK
    TEXT nama
    TEXT dosen
  }
  tugas {
    INTEGER id PK
    INTEGER mata_kuliah_id FK
    TEXT judul
    TEXT deskripsi
    INTEGER tenggat
    TEXT status
  }
```

### Tabel `mata_kuliah` (data induk)

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER | Primary key, autoincrement |
| `nama` | TEXT | Wajib diisi |
| `dosen` | TEXT | Opsional |

### Tabel `tugas` (data anak)

| Kolom | Tipe | Keterangan |
|---|---|---|
| `id` | INTEGER | Primary key, autoincrement |
| `mata_kuliah_id` | INTEGER | Foreign key ke `mata_kuliah.id`, wajib diisi |
| `judul` | TEXT | Wajib diisi |
| `deskripsi` | TEXT | Opsional |
| `tenggat` | INTEGER | Milidetik sejak epoch |
| `status` | TEXT | `belum` (default) atau `selesai` |

### Relasi dan integritas

- Satu mata kuliah memiliki banyak tugas (**satu ke banyak**).
- Foreign key `tugas.mata_kuliah_id` memakai `ON DELETE RESTRICT`.
- `PRAGMA foreign_keys = ON` dijalankan setiap kali database dibuka, karena di SQLite fitur ini
  tidak aktif secara default.
- **Saat data induk akan dihapus:** mata kuliah yang masih memiliki tugas **tidak dapat dihapus**.
  Aplikasi melempar `MataKuliahMasihDipakaiException` dan menampilkan pesan penjelasan kepada pengguna.
- Foreign key juga menolak penambahan tugas untuk mata kuliah yang tidak ada.

## 8. Aturan Bisnis Khusus Produk

Sebuah tugas dinyatakan **terlambat** jika memenuhi dua syarat sekaligus:

1. Tenggatnya sudah lewat dari waktu sekarang.
2. Statusnya masih **belum selesai**.

Tugas yang sudah selesai tidak pernah ditandai terlambat, sekalipun tenggatnya sudah lewat.
Aturan ini ada di `isTerlambat()` pada `lib/viewmodel/aturan_tugas.dart` dan dipakai oleh
tampilan daftar, filter Terlambat, dan ringkasan.

## 9. Hasil Uji Manual

Pengujian dilakukan pada: [isi: emulator/HP, versi Android] dengan data contoh fiktif.
Isi kolom **Hasil** dan **Lulus** setelah menguji.

| No | Skenario | Langkah singkat | Hasil diharapkan | Hasil | Lulus |
|---|---|---|---|---|---|
| 1 | Tambah mata kuliah | Tab Mata Kuliah, Tambah, isi data, Simpan | Muncul di daftar | | |
| 2 | Ubah mata kuliah | Ikon ubah, ganti nama, Simpan | Nama berubah, juga di daftar tugas | | |
| 3 | Tambah tugas | Tab Tugas, Tambah, isi semua kolom, Simpan | Muncul di daftar dan ringkasan | | |
| 4 | Ubah tugas | Ketuk tugas, ubah judul, Simpan | Judul berubah | | |
| 5 | Tandai selesai | Centang tugas | Judul tercoret, ringkasan berubah | | |
| 6 | Hapus tugas | Ikon hapus, konfirmasi | Hilang dari daftar dan ringkasan | | |
| 7 | Batal hapus | Ikon hapus, pilih Batal | Data tetap ada | | |
| 8 | Validasi form | Simpan dengan judul kosong dan tenggat belum dipilih | Muncul pesan kesalahan | | |
| 9 | Hapus mata kuliah bertugas | Hapus mata kuliah yang punya tugas | Ditolak dengan pesan penjelasan | | |
| 10 | Aturan terlambat | Tugas bertenggat kemarin dan belum selesai | Label Terlambat muncul, hilang setelah dicentang | | |
| 11 | Filter dan pencarian | Pilih filter status, mata kuliah, ketik kata kunci | Daftar menyesuaikan | | |
| 12 | Persistensi | Tutup paksa aplikasi, buka lagi | Semua data masih ada | | |
| 13 | Mode pesawat | Aktifkan mode pesawat, ulangi skenario 1 sampai 12 | Semua berjalan normal | | |

## 10. Pembagian Tugas

| Anggota | Fokus | Berkas utama |
|---|---|---|
| Anggota 1 | Data dan SQLite | `lib/data/`, `test/repository_test.dart`, `lib/main.dart` |
| Anggota 2 | ViewModel dan state management | `lib/viewmodel/`, `lib/app.dart`, `test/business_rule_test.dart`, `test/tugas_view_model_test.dart` |
| Anggota 3 | Antarmuka dan dokumentasi | `lib/view/`, `README.md`, `ANGGOTA.md` |

Nama lengkap, NIM, dan kontribusi tiap anggota ada di [ANGGOTA.md](ANGGOTA.md).

## 11. Catatan

- Seluruh data pada demo adalah **data contoh fiktif**.
- Aplikasi tidak memakai API jarak jauh, backend, login daring, maupun sinkronisasi cloud.
