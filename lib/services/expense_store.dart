import 'package:flutter/foundation.dart';

import '../models/expense.dart';
import 'database_service.dart';

String formatDate(DateTime d) {
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '${d.year.toString().padLeft(4, '0')}-$m-$day';
}

/// Holds the app state and notifies the UI when something changes.
class ExpenseStore extends ChangeNotifier {
  final _db = DatabaseService.instance;

  List<Expense> expenses = [];
  List<CategoryTotal> stats = [];
  Map<String, double> budgets = {};
  String month = formatDate(DateTime.now()).substring(0, 7);

  double get total => expenses.fold(0.0, (sum, e) => sum + e.amount);
  double get totalBudget => budgets.values.fold(0.0, (sum, v) => sum + v);

  Future<void> load() async {
    expenses = await _db.getExpenses(month);
    stats = await _db.getMonthlyStats(month);
    budgets = await _db.getBudgets();
    notifyListeners();
  }

  Future<void> add(Expense e) async {
    await _db.addExpense(e);
    await load();
  }

  Future<void> update(Expense e) async {
    await _db.updateExpense(e);
    await load();
  }

  Future<void> remove(int id) async {
    await _db.deleteExpense(id);
    await load();
  }

  Future<void> saveBudgets(Map<String, double> values) async {
    for (final entry in values.entries) {
      await _db.setBudget(entry.key, entry.value);
    }
    await load();
  }
}

final ExpenseStore store = ExpenseStore();
