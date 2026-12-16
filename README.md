# Wisata Banyuwangi

Aplikasi Flutter CRUD destinasi wisata Banyuwangi dengan arsitektur **MVVM**,
penyimpanan lokal **sqflite**, dan state management **provider** (`ChangeNotifier`).

## Anggota & Peran
| Nama | Peran | Pengujian |
|------|-------|-----------|
| Angger | 1. Model & Data | Unit test repository |
| Rian | 2. ViewModel | Unit test ViewModel |
| Yoga | 3. View | Widget test |

## Struktur
```
lib/
  models/            DestinationModel, DestinationOptions
  data/
    datasources/     DestinationDataSource (abstract) + SqfliteDestinationDataSource
    repositories/    DestinationRepository (abstract), Sqflite..., Fake...
  viewmodels/        DestinationViewModel
  views/screens/     HomeScreen, FormScreen, DetailScreen
  views/widgets/     kartu, tampilan loading/kosong/error, format harga
  main.dart          dependency injection (Provider)
test/repositories | test/viewmodels | test/widgets
```

## Alur data
`View -> DestinationViewModel -> DestinationRepository (abstract) -> DestinationDataSource -> SQLite`
dan kembali: SQLite -> Map -> `DestinationModel` -> ViewModel (state + `notifyListeners`) -> View (`context.watch`).

## Menjalankan
```
flutter pub get
flutter run
```

## Menjalankan test
```
flutter test
```

## Screenshot
(tambahkan di sini)
