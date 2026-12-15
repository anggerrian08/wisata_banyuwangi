import '../../models/destination_model.dart';

/// Kontrak akses data. ViewModel hanya mengenal class ini,
/// bukan sqflite/Firebase/dll, sehingga mudah diuji dengan data palsu.
abstract class DestinationRepository {
  Future<List<DestinationModel>> getAll();
  Future<DestinationModel?> getById(int id);
  Future<DestinationModel> add(DestinationModel destination);
  Future<DestinationModel> update(DestinationModel destination);
  Future<void> delete(int id);
}

class DestinationNotFoundException implements Exception {
  final int? id;
  const DestinationNotFoundException(this.id);

  @override
  String toString() => 'Destinasi dengan id $id tidak ditemukan';
}
