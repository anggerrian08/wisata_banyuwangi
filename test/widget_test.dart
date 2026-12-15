import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/fake_destination_repository.dart';
import 'package:katalog_wisata_banyuwangi/main.dart';
import 'package:katalog_wisata_banyuwangi/views/widgets/destination_card.dart';
import 'package:katalog_wisata_banyuwangi/views/widgets/state_views.dart';

import 'helpers/sample_data.dart';

/// Widget test (Peran 3 - View).
/// Test alur lengkap ada di test/widgets/home_flow_test.dart;
/// file ini berisi smoke test aplikasi dan test widget yang berdiri sendiri.
void main() {
  testWidgets('aplikasi menampilkan judul dan data dari repository', (tester) async {
    final repo = FakeDestinationRepository(
      initialData: [sampleDestination(name: 'Kawah Ijen')],
    );
    await tester.pumpWidget(KatalogWisataApp(repository: repo));
    await tester.pumpAndSettle();

    expect(find.text('Katalog Wisata Banyuwangi'), findsOneWidget);
    expect(find.text('Kawah Ijen'), findsOneWidget);
    expect(find.byKey(const Key('addButton')), findsOneWidget);
  });

  testWidgets('DestinationCard menampilkan nama, kategori, lokasi, harga',
      (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: DestinationCard(
          destination: sampleDestination(
            name: 'Pulau Merah',
            category: 'Pantai',
            location: 'Pesanggaran',
            ticketPrice: 10000,
          ),
          onTap: () => tapped = true,
        ),
      ),
    ));

    expect(find.text('Pulau Merah'), findsOneWidget);
    expect(find.text('Pantai • Pesanggaran'), findsOneWidget);
    expect(find.text('Rp 10000'), findsOneWidget);

    await tester.tap(find.byType(DestinationCard));
    expect(tapped, isTrue);
  });

  testWidgets('ErrorView menampilkan pesan dan memanggil onRetry', (tester) async {
    var retried = 0;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ErrorView(message: 'Gagal memuat', onRetry: () => retried++),
      ),
    ));

    expect(find.text('Gagal memuat'), findsOneWidget);
    await tester.tap(find.byKey(const Key('retryButton')));
    expect(retried, 1);
  });

  testWidgets('EmptyView dan LoadingView tampil', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: EmptyView())));
    expect(find.text('Belum ada destinasi wisata'), findsOneWidget);

    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: LoadingView())));
    expect(find.byKey(const Key('loadingIndicator')), findsOneWidget);
  });
}