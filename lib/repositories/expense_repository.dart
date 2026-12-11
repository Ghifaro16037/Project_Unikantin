import '../models/expense_item.dart';

abstract class ExpenseRepository {
  Future<List<ExpenseItem>> getAll();
  Future<void> add(ExpenseItem item);
  Future<void> update(ExpenseItem item);
  Future<void> remove(String id);
  Future<void> clear();
}