import 'package:flutter/material.dart';

import '../constants/categories.dart';
import '../models/expense.dart';
import '../services/expense_store.dart';

/// Add a new expense, or edit an existing one when [expense] is given.
class AddExpenseScreen extends StatefulWidget {
  final Expense? expense;

  const AddExpenseScreen({super.key, this.expense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late String _category;
  late DateTime _date;

  bool get _isEdit => widget.expense != null;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    _amount = TextEditingController(
      text: e == null
          ? ''
          : (e.amount == e.amount.roundToDouble()
              ? e.amount.toStringAsFixed(0)
              : e.amount.toString()),
    );
    _description = TextEditingController(text: e?.description ?? '');
    _category = e?.category ?? 'food';
    _date = e == null ? DateTime.now() : DateTime.parse(e.date);
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    final parsed = double.tryParse(_amount.text.trim().replaceAll(',', '.'));
    if (parsed == null || parsed <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid positive amount.')),
      );
      return;
    }

    final expense = Expense(
      id: widget.expense?.id,
      amount: parsed,
      category: _category,
      description: _description.text.trim(),
      date: formatDate(_date),
    );

    if (_isEdit) {
      await store.update(expense);
    } else {
      await store.add(expense);
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  InputDecoration _decoration({String? hint}) => InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: kMuted),
        filled: true,
        fillColor: kCard,
        contentPadding: const EdgeInsets.all(14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: kPrimary),
        ),
      );

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(top: 20, bottom: 8),
        child: Text(
          text.toUpperCase(),
          style: const TextStyle(
            color: kMuted,
            fontSize: 11,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.8,
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Expense' : 'Add Expense')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _label('Amount ($kCurrency)'),
          TextField(
            controller: _amount,
            autofocus: !_isEdit,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            style: const TextStyle(
              color: kText,
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
            decoration: _decoration(hint: '0.00'),
          ),
          _label('Category'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final cat in categories)
                GestureDetector(
                  onTap: () => setState(() => _category = cat.id),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: _category == cat.id
                          ? cat.color.withOpacity(0.13)
                          : kCard,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _category == cat.id ? cat.color : kBorder,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(cat.icon, style: const TextStyle(fontSize: 16)),
                        const SizedBox(width: 6),
                        Text(
                          cat.label,
                          style: TextStyle(
                            fontSize: 13,
                            color: _category == cat.id ? cat.color : kMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          _label('Description'),
          TextField(
            controller: _description,
            style: const TextStyle(color: kText, fontSize: 15),
            decoration: _decoration(hint: 'Optional note...'),
          ),
          _label('Date'),
          GestureDetector(
            onTap: _pickDate,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: kCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatDate(_date),
                      style: const TextStyle(color: kText, fontSize: 15)),
                  const Icon(Icons.calendar_today_outlined,
                      color: kMuted, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 52,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: kPrimary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _save,
              child: Text(
                _isEdit ? 'Save changes' : 'Add expense',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
