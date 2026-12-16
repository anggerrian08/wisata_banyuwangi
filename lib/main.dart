import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:katalog_wisata_banyuwangi/data/datasources/sqflite_destination_data_source.dart';
import 'package:provider/provider.dart';

import 'data/repositories/sqflite_destination_repository.dart';
import 'data/repositories/destination_repository.dart';
import 'data/repositories/fake_destination_repository.dart';
import 'data/repositories/sqflite_destination_repository.dart';
import 'viewmodels/destination_viewmodel.dart';
import 'views/screens/home_screen.dart';

/// Titik masuk + dependency injection (Peran 2).
///
/// Repository asli (sqflite) dipakai di Android/iOS/desktop.
/// sqflite tidak mendukung web, jadi di web dipakai FakeDestinationRepository
/// (data hanya di memori) supaya aplikasi tetap bisa dijalankan.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(KatalogWisataApp(repository: createRepository()));
}

/// Memilih implementasi repository. Semua kode lain hanya mengenal
/// [DestinationRepository] (abstract), bukan sqflite.
DestinationRepository createRepository() {
  if (kIsWeb) return FakeDestinationRepository();
  return SqfliteDestinationRepository(SqfliteDestinationDataSource());
}

class KatalogWisataApp extends StatelessWidget {
  const KatalogWisataApp({super.key, required this.repository});

  final DestinationRepository repository;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => DestinationViewModel(repository),
      child: MaterialApp(
        title: 'Katalog Wisata Banyuwangi',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}