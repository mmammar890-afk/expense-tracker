import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../constants/categories.dart';
import '../models/expense.dart';
import '../services/expense_store.dart';

class PiePainter extends CustomPainter {
  final List<CategoryTotal> data;
  final double totalAmount;

  PiePainter(this.data, this.totalAmount);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 6;
    final rect = Rect.fromCircle(center: center, radius: radius);

    double start = -math.pi / 2;
    for (final d in data) {
      final sweep = (d.total / totalAmount) * 2 * math.pi;
      final paint = Paint()
        ..color = getCategoryById(d.category).color
        ..style = PaintingStyle.fill;
      canvas.drawArc(rect, start, sweep, true, paint);
      start += sweep;
    }

    // hole in the middle (donut)
    canvas.drawCircle(
      center,
      size.width / 2 * 0.42,
      Paint()..color = kBackground,
    );
  }

  @override
  bool shouldRepaint(covariant PiePainter old) =>
      old.data != data || old.totalAmount != totalAmount;
}

class StatsTab extends StatelessWidget {
  const StatsTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        final stats = store.stats;
        final total = store.total;
        final size = MediaQuery.of(context).size.width * 0.55;

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
          children: [
            const Text(
              'Spending breakdown',
              style: TextStyle(
                color: kText,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            if (stats.isEmpty || total == 0)
              const Padding(
                padding: EdgeInsets.only(top: 48),
                child: Text(
                  'No data for this month',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kMuted, fontSize: 14),
                ),
              )
            else ...[
              Center(
                child: SizedBox(
                  width: size,
                  height: size,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CustomPaint(
                        size: Size(size, size),
                        painter: PiePainter(stats, total),
                      ),
                      Text(
                        '$kCurrency${total.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: kText,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              for (final s in stats) _StatRow(stat: s, total: total),
            ],
          ],
        );
      },
    );
  }
}

class _StatRow extends StatelessWidget {
  final CategoryTotal stat;
  final double total;

  const _StatRow({required this.stat, required this.total});

  @override
  Widget build(BuildContext context) {
    final cat = getCategoryById(stat.category);
    final pct = total > 0 ? (stat.total / total * 100).toStringAsFixed(0) : '0';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: kCard,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: cat.color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(cat.icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: 8),
              Text(cat.label,
                  style: const TextStyle(color: kText, fontSize: 14)),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$kCurrency${stat.total.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: kText,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text('$pct%',
                  style: const TextStyle(color: kMuted, fontSize: 12)),
            ],
          ),
        ],
      ),
    );
  }
}
