import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class ChartWidget extends StatelessWidget {
  final Map<String, double> data;
  
  const ChartWidget({super.key, required this.data});

  Color _getColor(String type) {
    switch (type) {
      case 'Stocks': return Colors.blue;
      case 'MF': return Colors.purple;
      case 'FD': return Colors.orange;
      case 'Gold': return Colors.amber;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeOutCirc,
      builder: (context, animValue, child) {
        List<PieChartSectionData> sections = [];
        double totalValue = data.values.fold(0.0, (sum, val) => sum + val);

        data.forEach((key, value) {
          double percentage = totalValue > 0 ? (value / totalValue) * 100 : 0;
          String label = animValue > 0.8 ? '$key\n${percentage.toStringAsFixed(1)}%' : '';
          
          sections.add(PieChartSectionData(
            color: _getColor(key),
            value: (value * animValue) == 0 ? 0.0001 : (value * animValue),
            title: label,
            radius: 60 + (10 * animValue),
            titleStyle: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
          ));
        });

        return Transform.scale(
          scale: 0.5 + (0.5 * animValue),
          child: SizedBox(
            height: 200,
            child: PieChart(
              PieChartData(
                sections: sections.isEmpty ? [PieChartSectionData(value: 1, color: Colors.grey.shade300!)] : sections,
                centerSpaceRadius: 40,
                sectionsSpace: 2,
              ),
              duration: const Duration(milliseconds: 0),
            ),
          ),
        );
      }
    );
  }
}
