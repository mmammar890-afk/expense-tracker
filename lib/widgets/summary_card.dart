import 'package:flutter/material.dart';

import '../constants/categories.dart';

const _monthNames = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December',
];

class SummaryCard extends StatelessWidget {
  final double total;
  final double budget; // 0 = no budget set
  final String month; // yyyy-MM

  const SummaryCard({
    super.key,
    required this.total,
    required this.budget,
    required this.month,
  });

  @override
  Widget build(BuildContext context) {
    final parts = month.split('-');
    final label = '${_monthNames[int.parse(parts[1]) - 1]} ${parts[0]}';
    final hasBudget = budget > 0;
    final remaining = budget - total;
    final percent =
        hasBudget ? (total / budget * 100).clamp(0.0, 100.0).toDouble() : 0.0;
    final over = hasBudget && remaining < 0;

    Color barColor = kPrimary;
    if (percent > 90) {
      barColor = const Color(0xFFEF4444);
    } else if (percent > 70) {
      barColor = const Color(0xFFF59E0B);
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 3,
            width: 48,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: kPrimary,
              borderRadius: BorderRadius.circular(99),
            ),
          ),
          Text(label, style: const TextStyle(color: kMuted, fontSize: 13)),
          const SizedBox(height: 4),
          Text(
            '$kCurrency${total.toStringAsFixed(2)}',
            style: const TextStyle(
              color: kText,
              fontSize: 38,
              fontWeight: FontWeight.w700,
            ),
          ),
          const Text('spent this month',
              style: TextStyle(color: kMuted, fontSize: 13)),
          if (hasBudget) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: percent / 100,
                minHeight: 6,
                backgroundColor: kBorder,
                valueColor: AlwaysStoppedAnimation<Color>(barColor),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              over
                  ? '$kCurrency${remaining.abs().toStringAsFixed(2)} over budget'
                  : '$kCurrency${remaining.toStringAsFixed(2)} remaining of '
                      '$kCurrency${budget.toStringAsFixed(2)}',
              style: TextStyle(
                color: over ? const Color(0xFFEF4444) : kMuted,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
