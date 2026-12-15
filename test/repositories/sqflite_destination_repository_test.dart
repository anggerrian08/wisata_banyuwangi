import 'package:flutter_test/flutter_test.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/destination_repository.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/sqflite_destination_repository.dart';

import '../fakes/fake_destination_data_source.dart';
import '../helpers/sample_data.dart';

void main() {
  late FakeDestinationDataSource dataSource;
  late SqfliteDestinationRepository repo;

  setUp(() {
    dataSource = FakeDestinationDataSource();
    repo = SqfliteDestinationRepository(dataSource);
  });

  group('SqfliteDestinationRepository (dengan fake data source)', () {
    test('add menyimpan map ke data source dan mengembalikan model ber-id', () async {
      final saved = await repo.add(sampleDestination(name: 'Kawah Ijen', ticketPrice: 100000));
      expect(saved.id, 1);
      expect(dataSource.rows[1]!['name'], 'Kawah Ijen');
      expect(dataSource.rows[1]!['ticket_price'], 100000);
    });

    test('getAll memetakan Map menjadi DestinationModel', () async {
      await repo.add(sampleDestination(name: 'A'));
      await repo.add(sampleDestination(name: 'B'));
      final all = await repo.getAll();
      expect(all.map((e) => e.name), ['B', 'A']);
    });

    test('getById mengembalikan null jika tidak ada', () async {
      expect(await repo.getById(7), isNull);
    });

    test('update mengubah baris di data source', () async {
      final saved = await repo.add(sampleDestination());
      await repo.update(saved.copyWith(location: 'Licin'));
      expect(dataSource.rows[saved.id]!['location'], 'Licin');
    });

    test('update tanpa id atau id tidak ada melempar DestinationNotFoundException', () {
      expect(() => repo.update(sampleDestination()),
          throwsA(isA<DestinationNotFoundException>()));
      expect(() => repo.update(sampleDestination(id: 99)),
          throwsA(isA<DestinationNotFoundException>()));
    });

    test('delete menghapus baris; id tidak ada melempar exception', () async {
      final saved = await repo.add(sampleDestination());
      await repo.delete(saved.id!);
      expect(dataSource.rows, isEmpty);
      expect(() => repo.delete(saved.id!),
          throwsA(isA<DestinationNotFoundException>()));
    });

    test('error dari data source diteruskan ke pemanggil', () {
      dataSource.errorToThrow = Exception('db error');
      expect(() => repo.getAll(), throwsException);
    });
  });
}
