import '../models/expense_item.dart';

class CsvExportService {
  String generateCsvContent(List<ExpenseItem> expenses) {
    final buffer = StringBuffer();
    buffer.writeln('ID,Tanggal,Nama Item,Kategori,Metode Bayar,Nominal');

    for (final item in expenses) {
      final escapedName = '"${item.namaItem.replaceAll('"', '""')}"';
      buffer.writeln(
        '${item.id},'
        '${item.tanggal.toIso8601String()},'
        '$escapedName,'
        '${item.kategori.label},'
        '${item.metodeBayar},'
        '${item.nominal.toStringAsFixed(0)}',
      );
    }

    return buffer.toString();
  }
}