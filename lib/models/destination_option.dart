/// Daftar pilihan yang valid untuk kategori dan lokasi (kecamatan).
/// Silakan tambah/ubah sesuai kebutuhan; validasi di ViewModel memakai daftar ini.
class DestinationOptions {
  const DestinationOptions._();

  static const List<String> categories = [
    'Alam',
    'Pantai',
    'Budaya',
    'Edukasi',
    'Kuliner',
  ];

  static const List<String> locations = [
    'Licin',
    'Glagah',
    'Pesanggaran',
    'Kalibaru',
    'Rogojampi',
    'Tegaldlimo',
    'Muncar',
    'Banyuwangi',
    'Wongsorejo',
    'Kalipuro',
  ];
}
