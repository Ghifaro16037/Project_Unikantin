import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'unikantin.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE expenses (
        id TEXT PRIMARY KEY NOT NULL,
        nama_item TEXT NOT NULL,
        nominal REAL NOT NULL CHECK(nominal > 0),
        kategori TEXT NOT NULL,
        tanggal TEXT NOT NULL,
        metode_bayar TEXT DEFAULT 'TUNAI'
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_expenses_tanggal ON expenses(tanggal DESC)',
    );
    await db.execute(
      'CREATE INDEX idx_expenses_kategori ON expenses(kategori)',
    );
  }
}