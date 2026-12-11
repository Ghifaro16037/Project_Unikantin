import 'expense_category.dart';

class ExpenseItem {
  final String id;
  final String namaItem;
  final double nominal;
  final ExpenseCategory kategori;
  final DateTime tanggal;
  final String metodeBayar;

  const ExpenseItem({
    required this.id,
    required this.namaItem,
    required this.nominal,
    required this.kategori,
    required this.tanggal,
    this.metodeBayar = 'TUNAI',
  });

  factory ExpenseItem.fromMap(Map<String, dynamic> map) {
    return ExpenseItem(
      id: map['id'] as String,
      namaItem: map['nama_item'] as String,
      nominal: (map['nominal'] as num).toDouble(),
      kategori: ExpenseCategory.fromCode(map['kategori'] as String),
      tanggal: DateTime.parse(map['tanggal'] as String),
      metodeBayar: (map['metode_bayar'] as String?) ?? 'TUNAI',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_item': namaItem,
      'nominal': nominal,
      'kategori': kategori.code,
      'tanggal': tanggal.toIso8601String(),
      'metode_bayar': metodeBayar,
    };
  }

  factory ExpenseItem.fromJson(Map<String, dynamic> json) =>
      ExpenseItem.fromMap(json);

  Map<String, dynamic> toJson() => toMap();
}