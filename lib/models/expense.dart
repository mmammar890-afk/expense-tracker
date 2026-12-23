class Expense {
  final int? id;
  final double amount;
  final String category;
  final String description;
  final String date; // yyyy-MM-dd

  Expense({
    this.id,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
  });

  factory Expense.fromMap(Map<String, Object?> map) {
    return Expense(
      id: map['id'] as int?,
      amount: (map['amount'] as num).toDouble(),
      category: map['category'] as String,
      description: (map['description'] as String?) ?? '',
      date: map['date'] as String,
    );
  }
}

class CategoryTotal {
  final String category;
  final double total;

  CategoryTotal(this.category, this.total);
}
