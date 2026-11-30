import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../models/expense_model.dart';
import '../utils/formatters.dart';

class ExpensesBreakdownChart extends StatelessWidget {
  final List<ExpenseModel> expenses;

  const ExpensesBreakdownChart({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    if (expenses.isEmpty) {
      return const SizedBox(height: 200, child: Center(child: Text('No expenses this month')));
    }

    // Aggregate expenses by category
    final Map<String, double> categoryTotals = {};
    for (var exp in expenses) {
      categoryTotals[exp.category] = (categoryTotals[exp.category] ?? 0) + exp.amount;
    }

    final chartData = categoryTotals.entries
        .map((e) => _ChartData(e.key, e.value, _getCategoryColor(e.key)))
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    final totalAmount = expenses.fold(0.0, (sum, exp) => sum + exp.amount);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE8E5DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Breakdown',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 220,
            child: SfCircularChart(
              margin: EdgeInsets.zero,
              tooltipBehavior: TooltipBehavior(enable: true, format: 'point.x: ₹point.y'),
              annotations: <CircularChartAnnotation>[
                CircularChartAnnotation(
                  widget: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total',
                        style: TextStyle(color: Color(0xFF757575), fontSize: 12),
                      ),
                      Text(
                        AppFormatters.formatINR(totalAmount),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold, 
                          fontSize: 16,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                )
              ],
              series: <CircularSeries>[
                DoughnutSeries<_ChartData, String>(
                  dataSource: chartData,
                  xValueMapper: (_ChartData data, _) => data.category,
                  yValueMapper: (_ChartData data, _) => data.value,
                  pointColorMapper: (_ChartData data, _) => data.color,
                  innerRadius: '75%',
                  radius: '100%',
                  cornerStyle: CornerStyle.bothCurve,
                  dataLabelSettings: const DataLabelSettings(isVisible: false),
                )
              ],
            ),
          ),
          const SizedBox(height: 16),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: chartData.map((data) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: data.color,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${data.category} (${((data.value / totalAmount) * 100).toStringAsFixed(0)}%)',
                    style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                  ),
                ],
              );
            }).toList(),
          )
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food':
        return Colors.orangeAccent;
      case 'Rent':
        return Colors.blueAccent;
      case 'Transport':
        return Colors.greenAccent;
      case 'Shopping':
        return Colors.purpleAccent;
      case 'Health':
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }
}

class _ChartData {
  final String category;
  final double value;
  final Color color;

  _ChartData(this.category, this.value, this.color);
}
