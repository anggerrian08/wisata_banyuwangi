import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/fake_destination_repository.dart';
import 'package:katalog_wisata_banyuwangi/main.dart';

import '../helpers/sample_data.dart';

Future<void> pumpApp(WidgetTester tester, FakeDestinationRepository repo) async {
  tester.view.physicalSize = const Size(800, 1600);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(KatalogWisataApp(repository: repo));
  await tester.pumpAndSettle();
}

Future<void> pickDropdown(WidgetTester tester, String fieldKey, String item) async {
  await tester.tap(find.byKey(Key(fieldKey)));
  await tester.pumpAndSettle();
  await tester.tap(find.text(item).last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('menampilkan state kosong saat belum ada data', (tester) async {
    await pumpApp(tester, FakeDestinationRepository());
    expect(find.text('Belum ada destinasi wisata'), findsOneWidget);
  });

  testWidgets('menampilkan loading lalu daftar data', (tester) async {
    final repo = FakeDestinationRepository(
      initialData: [sampleDestination(name: 'Kawah Ijen', category: 'Alam', location: 'Licin')],
      delay: const Duration(milliseconds: 100),
    );
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(KatalogWisataApp(repository: repo));
    await tester.pump(); // frame pertama: memicu load
    await tester.pump(const Duration(milliseconds: 10));
    expect(find.byKey(const Key('loadingIndicator')), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Kawah Ijen'), findsOneWidget);
    expect(find.byKey(const Key('loadingIndicator')), findsNothing);
  });

  testWidgets('menampilkan state error dan tombol Coba Lagi memulihkan', (tester) async {
    final repo = FakeDestinationRepository(errorToThrow: Exception('offline'));
    await pumpApp(tester, repo);
    expect(find.text('Coba Lagi'), findsOneWidget);

    repo.errorToThrow = null;
    await tester.tap(find.byKey(const Key('retryButton')));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada destinasi wisata'), findsOneWidget);
  });

  testWidgets('tombol Tambah membuka form dan validasi menolak isian kosong', (tester) async {
    final repo = FakeDestinationRepository();
    await pumpApp(tester, repo);

    await tester.tap(find.byKey(const Key('addButton')));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Destinasi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Nama destinasi wajib diisi'), findsOneWidget);
    expect(find.text('Pilih kategori wisata yang valid'), findsOneWidget);
    expect(find.text('Pilih lokasi (kecamatan) yang valid'), findsOneWidget);
    expect(find.text('Harga tiket wajib diisi (isi 0 jika gratis)'), findsOneWidget);
    expect(await repo.getAll(), isEmpty);
  });

  testWidgets('mengisi form, menyimpan, lalu item muncul di daftar', (tester) async {
    final repo = FakeDestinationRepository();
    await pumpApp(tester, repo);

    await tester.tap(find.byKey(const Key('addButton')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('nameField')), 'Pantai Boom');
    await pickDropdown(tester, 'categoryField', 'Pantai');
    await pickDropdown(tester, 'locationField', 'Licin');
    await tester.enterText(find.byKey(const Key('priceField')), '10000');
    await tester.enterText(find.byKey(const Key('descriptionField')), 'Pantai kota.');

    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.text('Pantai Boom'), findsOneWidget);
    expect(find.text('Belum ada destinasi wisata'), findsNothing);
    expect((await repo.getAll()).single.name, 'Pantai Boom');
  });

  testWidgets('detail -> ubah -> nama baru tampil', (tester) async {
    final repo = FakeDestinationRepository(
      initialData: [sampleDestination(id: 1, name: 'Pulau Merah')],
    );
    await pumpApp(tester, repo);

    await tester.tap(find.text('Pulau Merah'));
    await tester.pumpAndSettle();
    expect(find.text('Detail Destinasi'), findsOneWidget);

    await tester.tap(find.byKey(const Key('editButton')));
    await tester.pumpAndSettle();
    expect(find.text('Ubah Destinasi'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('nameField')), 'Pulau Merah Baru');
    await tester.tap(find.byKey(const Key('saveButton')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('detailName')), findsOneWidget);
    expect(find.text('Pulau Merah Baru'), findsWidgets);
    expect((await repo.getById(1))!.name, 'Pulau Merah Baru');
  });

  testWidgets('detail -> hapus -> kembali ke daftar kosong', (tester) async {
    final repo = FakeDestinationRepository(
      initialData: [sampleDestination(id: 1, name: 'Pulau Merah')],
    );
    await pumpApp(tester, repo);

    await tester.tap(find.text('Pulau Merah'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('deleteButton')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmDeleteButton')));
    await tester.pumpAndSettle();

    expect(find.text('Belum ada destinasi wisata'), findsOneWidget);
    expect(await repo.getAll(), isEmpty);
  });
}
