import '../models/expense_item.dart';
import 'expense_repository.dart';

class InMemoryExpenseRepository implements ExpenseRepository {
  final List<ExpenseItem> _items = [];

  @override
  Future<List<ExpenseItem>> getAll() async {
    final sorted = List<ExpenseItem>.from(_items)
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
    return List.unmodifiable(sorted);
  }

  @override
  Future<void> add(ExpenseItem item) async {
    _items.add(item);
  }

  @override
  Future<void> update(ExpenseItem item) async {
    final index = _items.indexWhere((e) => e.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  Future<void> remove(String id) async {
    _items.removeWhere((e) => e.id == id);
  }

  @override
  Future<void> clear() async {
    _items.clear();
  }
}