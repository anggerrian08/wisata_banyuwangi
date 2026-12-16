import 'package:flutter_test/flutter_test.dart';
import 'package:katalog_wisata_banyuwangi/data/repositories/fake_destination_repository.dart';
import 'package:katalog_wisata_banyuwangi/models/destination_model.dart';
import 'package:katalog_wisata_banyuwangi/viewmodels/destination_viewmodel.dart';

import '../helpers/sample_data.dart';

void main() {
  late FakeDestinationRepository repo;
  late DestinationViewModel vm;

  DestinationViewModel build({List<DestinationModel> initialData = const []}) {
    repo = FakeDestinationRepository(initialData: initialData);
    return DestinationViewModel(repo);
  }

  setUp(() => vm = build());

  group('memuat data', () {
    test('state awal adalah initial', () {
      expect(vm.state, ViewState.initial);
    });

    test('data kosong -> state empty', () async {
      await vm.loadDestinations();
      expect(vm.state, ViewState.empty);
      expect(vm.destinations, isEmpty);
    });

    test('ada data -> state success dan ringkasan benar', () async {
      vm = build(initialData: [
        sampleDestination(name: 'A', category: 'Pantai', ticketPrice: 10000),
        sampleDestination(name: 'B', category: 'Alam', ticketPrice: 30000),
        sampleDestination(name: 'C', category: 'Pantai', ticketPrice: 20000),
      ]);
      await vm.loadDestinations();
      expect(vm.state, ViewState.success);
      expect(vm.totalCount, 3);
      expect(vm.averagePrice, 20000);
      expect(vm.countByCategory, {'Pantai': 2, 'Alam': 1});
    });

    test('state melewati loading sebelum selesai', () async {
      final states = <ViewState>[];
      vm.addListener(() => states.add(vm.state));
      await vm.loadDestinations();
      expect(states, [ViewState.loading, ViewState.empty]);
    });

    test('repository melempar exception -> state error dengan pesan', () async {
      repo.errorToThrow = Exception('koneksi putus');
      await vm.loadDestinations();
      expect(vm.state, ViewState.error);
      expect(vm.errorMessage, contains('koneksi putus'));
    });

    test('muat ulang setelah error berhasil -> pulih', () async {
      repo.errorToThrow = Exception('x');
      await vm.loadDestinations();
      repo.errorToThrow = null;
      await vm.loadDestinations();
      expect(vm.state, ViewState.empty);
      expect(vm.errorMessage, isNull);
    });
  });

  group('validasi input', () {
    test('nama kosong ditolak dan tidak disimpan', () async {
      final ok = await vm.addDestination(sampleDestination(name: '   '));
      expect(ok, isFalse);
      expect(vm.validationErrors.containsKey('name'), isTrue);
      expect(await repo.getAll(), isEmpty);
    });

    test('harga negatif ditolak', () async {
      final ok = await vm.addDestination(sampleDestination(ticketPrice: -1));
      expect(ok, isFalse);
      expect(vm.validationErrors.containsKey('ticketPrice'), isTrue);
    });

    test('harga 0 (gratis) diterima', () async {
      expect(await vm.addDestination(sampleDestination(ticketPrice: 0)), isTrue);
    });

    test('kategori di luar daftar ditolak', () async {
      final ok = await vm.addDestination(sampleDestination(category: 'Antariksa'));
      expect(ok, isFalse);
      expect(vm.validationErrors.containsKey('category'), isTrue);
    });

    test('lokasi di luar daftar ditolak', () async {
      final ok = await vm.addDestination(sampleDestination(location: 'Jakarta'));
      expect(ok, isFalse);
      expect(vm.validationErrors.containsKey('location'), isTrue);
    });

    test('validatePriceText menangani kosong, huruf, negatif, dan valid', () {
      expect(vm.validatePriceText(''), isNotNull);
      expect(vm.validatePriceText('abc'), isNotNull);
      expect(vm.validatePriceText('-5'), isNotNull);
      expect(vm.validatePriceText('15000'), isNull);
    });
  });

  group('tambah / ubah / hapus', () {
    test('tambah sukses -> state success dan data tersimpan (dirapikan)', () async {
      final ok = await vm.addDestination(
        sampleDestination(name: '  Pantai Boom  ', imageUrl: '   '),
      );
      expect(ok, isTrue);
      expect(vm.state, ViewState.success);
      expect(vm.destinations.single.name, 'Pantai Boom');
      expect(vm.destinations.single.id, isNotNull);
    });

    test('ubah sukses', () async {
      await vm.addDestination(sampleDestination(name: 'Lama'));
      final saved = vm.destinations.single;
      final ok = await vm.updateDestination(saved.copyWith(name: 'Baru'));
      expect(ok, isTrue);
      expect(vm.findById(saved.id!)!.name, 'Baru');
    });

    test('ubah dengan input tidak valid ditolak dan data lama tetap', () async {
      await vm.addDestination(sampleDestination(name: 'Lama'));
      final saved = vm.destinations.single;
      final ok = await vm.updateDestination(saved.copyWith(name: ''));
      expect(ok, isFalse);
      expect(vm.findById(saved.id!)!.name, 'Lama');
    });

    test('ubah data tanpa id gagal', () async {
      expect(await vm.updateDestination(sampleDestination()), isFalse);
      expect(vm.actionError, isNotNull);
    });

    test('ubah id yang tidak ada -> false dengan actionError', () async {
      expect(await vm.updateDestination(sampleDestination(id: 99)), isFalse);
      expect(vm.actionError, isNotNull);
    });

    test('hapus sukses -> state empty bila data habis', () async {
      await vm.addDestination(sampleDestination());
      final id = vm.destinations.single.id!;
      expect(await vm.deleteDestination(id), isTrue);
      expect(vm.state, ViewState.empty);
      expect(vm.destinations, isEmpty);
    });

    test('hapus satu dari dua data -> tetap success', () async {
      await vm.addDestination(sampleDestination(name: 'A'));
      await vm.addDestination(sampleDestination(name: 'B'));
      await vm.deleteDestination(vm.destinations.first.id!);
      expect(vm.state, ViewState.success);
      expect(vm.totalCount, 1);
    });

    test('repository error saat tambah -> false, actionError terisi, daftar tidak berubah', () async {
      await vm.addDestination(sampleDestination(name: 'Awal'));
      repo.errorToThrow = Exception('disk penuh');
      final ok = await vm.addDestination(sampleDestination(name: 'Gagal'));
      expect(ok, isFalse);
      expect(vm.actionError, contains('disk penuh'));
      expect(vm.destinations.map((d) => d.name), ['Awal']);
      expect(vm.isSaving, isFalse);
    });

    test('repository error saat hapus -> false', () async {
      await vm.addDestination(sampleDestination());
      final id = vm.destinations.single.id!;
      repo.errorToThrow = Exception('gagal');
      expect(await vm.deleteDestination(id), isFalse);
      expect(vm.totalCount, 1);
    });
  });
}
