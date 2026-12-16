import 'package:katalog_wisata_banyuwangi/data/datasources/destination_data_source.dart';

/// Data source palsu (in-memory) untuk menguji SqfliteDestinationRepository
/// tanpa database sungguhan.
class FakeDestinationDataSource implements DestinationDataSource {
  final Map<int, Map<String, Object?>> rows = {};
  int _nextId = 1;
  Object? errorToThrow;

  void _check() {
    if (errorToThrow != null) throw errorToThrow!;
  }

  @override
  Future<List<Map<String, Object?>>> queryAll() async {
    _check();
    final ids = rows.keys.toList()..sort((a, b) => b.compareTo(a));
    return ids.map((id) => Map<String, Object?>.from(rows[id]!)).toList();
  }

  @override
  Future<Map<String, Object?>?> queryById(int id) async {
    _check();
    final row = rows[id];
    return row == null ? null : Map<String, Object?>.from(row);
  }

  @override
  Future<int> insert(Map<String, Object?> map) async {
    _check();
    final id = _nextId++;
    rows[id] = {...map, 'id': id};
    return id;
  }

  @override
  Future<int> update(Map<String, Object?> map) async {
    _check();
    final id = map['id'] as int?;
    if (id == null || !rows.containsKey(id)) return 0;
    rows[id] = Map<String, Object?>.from(map);
    return 1;
  }

  @override
  Future<int> delete(int id) async {
    _check();
    return rows.remove(id) == null ? 0 : 1;
  }
}
