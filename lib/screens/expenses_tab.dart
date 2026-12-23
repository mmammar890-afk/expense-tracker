import 'package:flutter/material.dart';

import '../constants/categories.dart';
import '../services/expense_store.dart';
import '../widgets/expense_item.dart';
import '../widgets/summary_card.dart';
import 'add_expense_screen.dart';

class ExpensesTab extends StatelessWidget {
  const ExpensesTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final items = store.expenses;
        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: items.isEmpty ? 2 : items.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return SummaryCard(
                total: store.total,
                budget: store.totalBudget,
                month: store.month,
              );
            }
            if (items.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Text(
                  'No expenses this month\nTap + to add one',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kMuted, fontSize: 14, height: 1.6),
                ),
              );
            }
            final expense = items[index - 1];
            return ExpenseItem(
              expense: expense,
              onEdit: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    fullscreenDialog: true,
                    builder: (_) => AddExpenseScreen(expense: expense),
                  ),
                );
              },
              onDelete: () => store.remove(expense.id!),
            );
          },
        );
      },
    );
  }
}
