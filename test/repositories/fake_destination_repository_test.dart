import 'package:flutter_test/flutter_test.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/destination_repository.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/fake_destination_repository.dart';

import '../helpers/sample_data.dart';

void main() {
  late FakeDestinationRepository repo;

  setUp(() => repo = FakeDestinationRepository());

  group('FakeDestinationRepository CRUD', () {
    test('awalnya kosong', () async {
      expect(await repo.getAll(), isEmpty);
    });

    test('add memberi id dan data muncul di getAll', () async {
      final saved = await repo.add(sampleDestination(name: 'Kawah Ijen'));
      expect(saved.id, isNotNull);
      final all = await repo.getAll();
      expect(all.length, 1);
      expect(all.first.name, 'Kawah Ijen');
    });

    test('id yang diberikan add selalu berbeda', () async {
      final a = await repo.add(sampleDestination(name: 'A'));
      final b = await repo.add(sampleDestination(name: 'B'));
      expect(a.id, isNot(b.id));
    });

    test('getById mengembalikan data atau null', () async {
      final saved = await repo.add(sampleDestination());
      expect(await repo.getById(saved.id!), saved);
      expect(await repo.getById(999), isNull);
    });

    test('update mengubah data yang ada', () async {
      final saved = await repo.add(sampleDestination());
      await repo.update(saved.copyWith(name: 'Nama Baru'));
      expect((await repo.getById(saved.id!))!.name, 'Nama Baru');
    });

    test('update id yang tidak ada melempar DestinationNotFoundException', () {
      expect(
        () => repo.update(sampleDestination(id: 42)),
        throwsA(isA<DestinationNotFoundException>()),
      );
    });

    test('delete menghapus data', () async {
      final saved = await repo.add(sampleDestination());
      await repo.delete(saved.id!);
      expect(await repo.getAll(), isEmpty);
    });

    test('delete id yang tidak ada melempar exception', () {
      expect(() => repo.delete(1), throwsA(isA<DestinationNotFoundException>()));
    });

    test('errorToThrow membuat semua operasi gagal', () async {
      repo.errorToThrow = Exception('boom');
      expect(() => repo.getAll(), throwsException);
      expect(() => repo.add(sampleDestination()), throwsException);
    });
  });
}
