/// Kontrak sumber data mentah (Map). Repository memetakan Map <-> Model.
/// Dengan kontrak ini, repository bisa diuji memakai data source palsu.
abstract class DestinationDataSource {
  Future<List<Map<String, Object?>>> queryAll();
  Future<Map<String, Object?>?> queryById(int id);
  Future<int> insert(Map<String, Object?> map); // mengembalikan id baru
  Future<int> update(Map<String, Object?> map); // jumlah baris terubah
  Future<int> delete(int id); // jumlah baris terhapus
}
