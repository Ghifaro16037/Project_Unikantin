enum ExpenseCategory {
  makanan('MAKANAN', 'Makanan'),
  minuman('MINUMAN', 'Minuman'),
  camilan('CAMILAN', 'Camilan'),
  lainnya('LAINNYA', 'Lainnya');

  final String code;
  final String label;

  const ExpenseCategory(this.code, this.label);

  static ExpenseCategory fromCode(String code) {
    return ExpenseCategory.values.firstWhere(
      (e) => e.code.toUpperCase() == code.toUpperCase(),
      orElse: () => ExpenseCategory.lainnya,
    );
  }
}