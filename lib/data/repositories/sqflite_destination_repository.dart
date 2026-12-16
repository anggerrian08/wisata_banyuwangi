import '../../models/destination_model.dart';
import '../datasources/destination_data_source.dart';
import 'destination_repository.dart';

/// Repository utama (penyimpanan lokal). Data source di-inject agar bisa diuji.
class SqfliteDestinationRepository implements DestinationRepository {
  SqfliteDestinationRepository(this._dataSource);

  final DestinationDataSource _dataSource;

  @override
  Future<List<DestinationModel>> getAll() async {
    final rows = await _dataSource.queryAll();
    return rows.map(DestinationModel.fromMap).toList();
  }

  @override
  Future<DestinationModel?> getById(int id) async {
    final row = await _dataSource.queryById(id);
    return row == null ? null : DestinationModel.fromMap(row);
  }

  @override
  Future<DestinationModel> add(DestinationModel destination) async {
    final id = await _dataSource.insert(destination.toMap());
    return destination.copyWith(id: id);
  }

  @override
  Future<DestinationModel> update(DestinationModel destination) async {
    final id = destination.id;
    if (id == null) throw const DestinationNotFoundException(null);
    final affected = await _dataSource.update(destination.toMap());
    if (affected == 0) throw const DestinationNotFoundException(null);
    return destination;
  }

  @override
  Future<void> delete(int id) async {
    final affected = await _dataSource.delete(id);
    if (affected == 0) throw DestinationNotFoundException(id);
  }
}

