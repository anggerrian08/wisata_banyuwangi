# AI Usage Log – Kelompok [ISI NOMOR/NAMA KELOMPOK]

Aplikasi: **Katalog Wisata Banyuwangi** (Flutter, MVVM, sqflite, provider)

> Catatan: log ini ditulis jujur sesuai penggunaan AI selama pengerjaan. Setiap kode
> yang dikumpulkan sudah dibaca dan dapat dijelaskan oleh penulisnya.

---

## [Angger Ade Rian Dipa] – Peran 1: Model & Data

**Tanggung jawab:** class model (`fromMap`/`toMap`), abstract repository beserta implementasinya (sqflite),
FakeRepository, data source, dan unit test repository.

**Tools AI yang dipakai:** Claude (Anthropic), lewat chat web/aplikasi.

| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 2 | 12-12 | Claude | Error `databaseFactory not initialized` saat jalan di Chrome | Sebagian | AI menjelaskan sqflite tidak mendukung web. Dua opsi diberikan (`sqflite_common_ffi_web` atau emulator Android). Saya **tidak** memasang package web, dan memilih memakai `FakeDestinationRepository` saat `kIsWeb` di `main.dart` serta SQLite asli di Android. Alasannya: tidak menambah dependensi baru dan sesuai target aplikasi mobile. |
| 3 | 12-12 | Claude | Cara menambah opsi pengujian di HP (flutter run hanya menampilkan Chrome dan Edge) | Ya | Mengikuti langkah USB debugging dan `flutter devices`/`flutter doctor` untuk menyiapkan perangkat Android. |
| 4 | 12-12 | Claude | Memeriksa pembagian jobdesk per peran berdasarkan PDF penugasan | Ya | Dipakai sebagai acuan alur kerja Peran 1 (kontrak, Fake, data source, repository, test). Saya menyesuaikan dengan pembagian kelompok kami dan menambah catatan di README bagian anggota dan peran. |
| 5 | 15-12 | Claude | Mengecek apakah project sudah sesuai lembar penugasan (upload zip) | Sebagian | AI menemukan folder platform dan `AI_LOG.md` belum ada. Saran `price_format.dart`/`formatRupiah` **tidak saya pakai** karena bukan bagian lapisan saya dan tidak sesuai versi project terbaru kelompok (lihat bagian Kesalahan AI). |
| 6 | 16-12 | Claude | Banyak error merah (`destination_models.dart`, `destination_option.dart`, `sqlite_...` vs `sqflite_...`) | Ya | Saya me-rename `destination_models.dart` menjadi `destination_model.dart`, `destination_option.dart` menjadi `destination_options.dart`, dan menyamakan semua `import` dengan nama file. Alasannya: Dart membedakan nama file persis, dan file lain mengimpor nama tanpa "s". |
| 7 | 16-12 | Claude | `SqfliteDestinationDataSource isn't defined`, `FakeDestinationDataSource` undefined | Ya | Setelah `git pull`, folder `lib/data/datasources/` terisi. Saya menghapus file kosong (0 byte) di `lib/data/`, memastikan nama class di file sama dengan yang dipanggil di `main.dart`, dan mengisi `test/fakes/fake_destination_data_source.dart` serta `test/helpers/sample_data.dart` (menambah argumen `imageUrl` yang terlewat). |
| 8 | 16-12 | Claude | Cara mengetahui nama class/fungsi yang benar | Ya | Dipakai sebagai teknik debugging: Ctrl+klik, F12, Ctrl+T, dan Quick Fix (Ctrl+.). Saya memakainya untuk mencocokkan nama class dengan deklarasinya. |
| 9 | 16-12 | Claude | Minta penjelasan tugas Peran 1 dan alasan abstract repository | Ya (untuk belajar) | Tidak ada kode dari jawaban ini yang disalin. Dipakai untuk memahami alur `View → ViewModel → Repository → DataSource → SQLite` dan persiapan demo. |
| 10 | 16-12 | Claude | Penjelasan lengkap tiap fungsi di file Peran 1 | Ya (untuk belajar) | Saya membandingkan penjelasan dengan kode sendiri baris per baris, lalu menandai bagian yang perlu saya latih untuk demo (`fromMap`/`toMap`, `copyWith`, `getAll`, `update`). |

### Refleksi singkat

- **Bagian yang paling banyak dibantu AI:** debugging error import , serta
  memahami konsep abstract repository dan alur data untuk persiapan demo.
- **Kesalahan AI yang saya temukan dan perbaiki:**
  - AI sempat menyimpulkan folder `lib/data` hilang, padahal folder itu hanya tertutup di panel Explorer.
    Saya cek langsung dan membuktikan folder itu ada; masalah sebenarnya adalah file kosong dan nama class yang tidak cocok.
  - AI menyarankan menambah `price_format.dart` dan mengubah `DestinationCard`/`DetailScreen` yang ternyata
    bukan bagian versi project kami dan bukan lapisan saya. Saran itu saya tolak.
  - AI menyebut nama package `wisata_banyuwangi`, padahal `pubspec.yaml` memakai `katalog_wisata_banyuwangi`.
    Saya memeriksa `pubspec.yaml` dan memakai nama yang benar.
- **Hal yang saya pelajari:** peran abstract repository (ViewModel tidak bergantung pada SQLite),
  perbedaan Repository dan DataSource, fungsi `toMap`/`fromMap`/`copyWith`, serta cara membaca pesan
  error Dart (`uri_does_not_exist`, `undefined_class`). Kontrak model dan repository bukan hasil AI
  [KONFIRMASI SESUAI KENYATAAN: kontrak disusun oleh anggota kelompok di hari pertama].

---

## [NAMA ANGGOTA 2] – Peran 2: ViewModel

| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 1 | ... | ... | ... | ... | ... |

### Refleksi singkat
- Bagian yang paling banyak dibantu AI:
- Kesalahan AI yang saya temukan dan perbaiki:
- Hal yang saya pelajari:

---

## [NAMA ANGGOTA 3] – Peran 3: View

| No | Tanggal | Tools AI | Prompt (ringkas) | Hasil dipakai? | Perubahan yang saya lakukan & alasannya |
|----|---------|----------|------------------|----------------|------------------------------------------|
| 1 | ... | ... | ... | ... | ... |

### Refleksi singkat
- Bagian yang paling banyak dibantu AI:
- Kesalahan AI yang saya temukan dan perbaiki:
- Hal yang saya pelajari:
