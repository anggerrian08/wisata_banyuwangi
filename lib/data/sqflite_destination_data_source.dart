import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'destination_data_source.dart';

/// Akses langsung ke SQLite. Hanya lapisan ini yang mengenal sqflite.
class SqfliteDestinationDataSource implements DestinationDataSource {
  SqfliteDestinationDataSource({this.databaseName = 'katalog_wisata.db'});

  static const String table = 'destinations';
  final String databaseName;
  Database? _db;

  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), databaseName);
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $table (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            location TEXT NOT NULL,
            ticket_price INTEGER NOT NULL,
            description TEXT NOT NULL,
            image_url TEXT
          )
        ''');
        // Data contoh agar aplikasi tidak kosong saat pertama dibuka.
        // Harga hanya contoh; silakan sesuaikan/verifikasi sendiri.
        for (final seed in _seedData) {
          await db.insert(table, seed);
        }
      },
    );
  }

  static const List<Map<String, Object?>> _seedData = [
    {
      'name': 'Kawah Ijen',
      'category': 'Alam',
      'location': 'Licin',
      'ticket_price': 100000,
      'description': 'Pendakian ke kawah dengan danau berwarna toska dan '
          'fenomena api biru.',
      'image_url': null,
    },
    {
      'name': 'Pantai Pulau Merah',
      'category': 'Pantai',
      'location': 'Pesanggaran',
      'ticket_price': 10000,
      'description': 'Pantai dengan bukit kecil berpasir merah, populer untuk '
          'berselancar dan melihat matahari terbenam.',
      'image_url': null,
    },
    {
      'name': 'Desa Wisata Kemiren',
      'category': 'Budaya',
      'location': 'Glagah',
      'ticket_price': 0,
      'description': 'Kampung adat suku Osing dengan kuliner, tarian, dan '
          'tradisi khas.',
      'image_url': null,
    },
  ];

  @override
  Future<List<Map<String, Object?>>> queryAll() async {
    final db = await _database;
    return db.query(table, orderBy: 'id DESC');
  }

  @override
  Future<Map<String, Object?>?> queryById(int id) async {
    final db = await _database;
    final rows = await db.query(table, where: 'id = ?', whereArgs: [id], limit: 1);
    return rows.isEmpty ? null : rows.first;
  }

  @override
  Future<int> insert(Map<String, Object?> map) async {
    final db = await _database;
    return db.insert(table, map);
  }

  @override
  Future<int> update(Map<String, Object?> map) async {
    final db = await _database;
    return db.update(table, map, where: 'id = ?', whereArgs: [map['id']]);
  }

  @override
  Future<int> delete(int id) async {
    final db = await _database;
    return db.delete(table, where: 'id = ?', whereArgs: [id]);
  }
}
