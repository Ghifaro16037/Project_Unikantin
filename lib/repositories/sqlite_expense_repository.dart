import 'package:sqflite/sqflite.dart';
import '../models/expense_item.dart';
import '../services/database_helper.dart';
import 'expense_repository.dart';

class SqliteExpenseRepository implements ExpenseRepository {
  final DatabaseHelper _dbHelper;

  SqliteExpenseRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  @override
  Future<List<ExpenseItem>> getAll() async {
    final db = await _dbHelper.database;
    final maps = await db.query(
      'expenses',
      orderBy: 'tanggal DESC',
    );
    return maps.map((map) => ExpenseItem.fromMap(map)).toList();
  }

  @override
  Future<void> add(ExpenseItem item) async {
    final db = await _dbHelper.database;
    await db.insert(
      'expenses',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> update(ExpenseItem item) async {
    final db = await _dbHelper.database;
    await db.update(
      'expenses',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  @override
  Future<void> remove(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      'expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<void> clear() async {
    final db = await _dbHelper.database;
    await db.delete('expenses');
    await db.execute('VACUUM');
  }
}