# Pengelola Tugas Kuliah

Aplikasi Pengelola Tugas Kuliah merupakan aplikasi berbasis Flutter yang digunakan untuk membantu mahasiswa mengelola tugas perkuliahan.

## Fitur Aplikasi

- Menambahkan dan mengelola tugas kuliah.
- Melihat daftar tugas.
- Mengelompokkan tugas berdasarkan status.
- Mengelola mata kuliah.
- Melihat ringkasan dan statistik tugas.
- Memantau deadline tugas.

## Teknologi

- Flutter
- Dart
- SQLite
- Provider
- Material Design 3

## Struktur Project

```text
lib/
├── data/
├── view/
│   ├── widgets/
│   ├── beranda_page.dart
│   ├── tugas_list_page.dart
│   ├── tugas_form_page.dart
│   ├── mata_kuliah_page.dart
│   └── ringkasan_page.dart
├── viewmodel/
├── app.dart
└── main.dart

docs/
```

## Cara Menjalankan

1. Clone repository.
2. Masuk ke folder project.
3. Jalankan perintah:

```bash
flutter pub get
flutter run
```

## Arsitektur

Project menggunakan pendekatan MVVM (Model-View-ViewModel).

- Model: mengelola struktur data.
- View: menampilkan antarmuka aplikasi.
- ViewModel: mengelola state dan logika presentasi.
- Repository: menjadi penghubung antara ViewModel dan sumber data.

## Pengembangan

Project dikembangkan secara berkelompok dengan pembagian tanggung jawab pada bagian data, ViewModel, serta UI dan dokumentasi.
