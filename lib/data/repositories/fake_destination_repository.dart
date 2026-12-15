import '../../models/destination_model.dart';
import 'destination_repository.dart';

/// Implementasi in-memory untuk unit test, widget test, dan kerja paralel.
/// Isi [errorToThrow] untuk mensimulasikan kegagalan pada semua operasi.
class FakeDestinationRepository implements DestinationRepository {
  FakeDestinationRepository({
    List<DestinationModel> initialData = const [],
    this.delay = Duration.zero,
    this.errorToThrow,
  }) {
    for (final d in initialData) {
      final id = d.id ?? _nextId++;
      _items[id] = d.copyWith(id: id);
      if (id >= _nextId) _nextId = id + 1;
    }
  }

  final Map<int, DestinationModel> _items = {};
  int _nextId = 1;

  Duration delay;
  Object? errorToThrow;

  Future<void> _simulate() async {
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<List<DestinationModel>> getAll() async {
    await _simulate();
    final list = _items.values.toList()..sort((a, b) => b.id!.compareTo(a.id!));
    return list;
  }

  @override
  Future<DestinationModel?> getById(int id) async {
    await _simulate();
    return _items[id];
  }

  @override
  Future<DestinationModel> add(DestinationModel destination) async {
    await _simulate();
    final saved = destination.copyWith(id: _nextId++);
    _items[saved.id!] = saved;
    return saved;
  }

  @override
  Future<DestinationModel> update(DestinationModel destination) async {
    await _simulate();
    final id = destination.id;
    if (id == null || !_items.containsKey(id)) {
      throw DestinationNotFoundException(id);
    }
    _items[id] = destination;
    return destination;
  }

  @override
  Future<void> delete(int id) async {
    await _simulate();
    if (_items.remove(id) == null) throw DestinationNotFoundException(id);
  }
}
