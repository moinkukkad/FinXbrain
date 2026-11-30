import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';
import '../../../../utils/financial_formulas.dart';

class LumpsumCalculatorWidget extends StatefulWidget {
  const LumpsumCalculatorWidget({Key? key}) : super(key: key);

  @override
  _LumpsumCalculatorWidgetState createState() => _LumpsumCalculatorWidgetState();
}

class _LumpsumCalculatorWidgetState extends State<LumpsumCalculatorWidget> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _investmentController = TextEditingController();
  final TextEditingController _rateController = TextEditingController();
  final TextEditingController _yearsController = TextEditingController();
  final TextEditingController _inflationController = TextEditingController(text: "6.0");

  double _totalInvested = 0;
  double _futureValue = 0;
  double _interestEarned = 0;
  bool _hasCalculated = false;
  String _timeUnit = 'Years';
  bool _adjustInflation = false;

  final Color primaryColor = const Color(0xFF1A3C34);
  final Color accentColor = const Color(0xFFC9A84C);

  void _calculate() {
    if (_formKey.currentState!.validate()) {
      final double investment = double.parse(_investmentController.text);
      final double rate = double.parse(_rateController.text);
      final double timeValue = double.parse(_yearsController.text);
      final double years = _timeUnit == 'Years' ? timeValue : timeValue / 12.0;

      final result = FinancialFormulas.calculateLumpsum(investment, rate, years);

      setState(() {
        _totalInvested = result['totalInvested'];
        double rawFV = result['futureValue'];
        if (_adjustInflation) {
            double infRate = double.tryParse(_inflationController.text) ?? 6.0;
            _futureValue = rawFV / pow(1 + (infRate / 100), years);
            _interestEarned = _futureValue - _totalInvested;
        } else {
            _futureValue = rawFV;
            _interestEarned = result['interestEarned'];
        }
        _hasCalculated = true;
      });
    }
  }

  void _reset() {
    _investmentController.clear();
    _rateController.clear();
    _yearsController.clear();
    _inflationController.text = "6.0";
    setState(() {
      _totalInvested = 0;
      _futureValue = 0;
      _interestEarned = 0;
      _hasCalculated = false;
      _adjustInflation = false;
      _timeUnit = 'Years';
    });
  }

  String _getInsight(double value) {
    if (value > 10000000) return "You are on track for financial independence!";
    if (value > 5000000) return "At this rate, you've secured a luxury downpayment.";
    if (value > 1000000) return "A solid foundation for your financial goals.";
    return "Great start! Let the power of compounding work.";
  }

  Widget _buildAnimatedNumber(String label, double endValue, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: endValue),
          duration: const Duration(seconds: 1),
          builder: (context, value, child) {
            return Text(
              '₹${value.toStringAsFixed(2)}',
              style: TextStyle(fontSize: 18, color: color, fontWeight: FontWeight.bold),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _investmentController,
              decoration: const InputDecoration(
                labelText: 'Total Investment',
                prefixText: '₹ ',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) => value!.isEmpty ? 'Enter amount' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _rateController,
              decoration: const InputDecoration(
                labelText: 'Expected Return Rate (%)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: (value) => value!.isEmpty ? 'Enter rate' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _yearsController,
                    decoration: InputDecoration(
                      labelText: 'Time Period',
                      border: const OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) => value!.isEmpty ? 'Enter time' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 1,
                  child: DropdownButtonFormField<String>(
                    value: _timeUnit,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 15),
                    ),
                    items: ['Years', 'Months']
                        .map((unit) => DropdownMenuItem(value: unit, child: Text(unit)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _timeUnit = val);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Adjust for Inflation', style: TextStyle(fontWeight: FontWeight.bold)),
              subtitle: const Text('See the real purchasing power of your wealth', style: TextStyle(fontSize: 12)),
              value: _adjustInflation,
              activeColor: primaryColor,
              onChanged: (val) {
                setState(() => _adjustInflation = val);
                if (_hasCalculated) _calculate();
              },
            ),
            if (_adjustInflation) ...[
                const SizedBox(height: 8),
                TextFormField(
                  controller: _inflationController,
                  decoration: const InputDecoration(
                    labelText: 'Expected Inflation Rate (%)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (_) {
                      if (_hasCalculated) _calculate();
                  },
                ),
            ],
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _calculate,
                  style: ElevatedButton.styleFrom(backgroundColor: primaryColor, foregroundColor: Colors.white),
                  child: const Text('Calculate'),
                ),
                ElevatedButton(
                  onPressed: _reset,
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.grey, foregroundColor: Colors.white),
                  child: const Text('Reset'),
                ),
              ],
            ),
            if (_hasCalculated) ...[
              const SizedBox(height: 32),
              SizedBox(
                height: 200,
                child: PieChart(
                  PieChartData(
                    sections: [
                      PieChartSectionData(
                        color: primaryColor,
                        value: _totalInvested,
                        title: 'Invested',
                        radius: 50,
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                      PieChartSectionData(
                        color: accentColor,
                        value: _interestEarned > 0 ? _interestEarned : 0,
                        title: 'Returns',
                        radius: 50,
                        titleStyle: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ],
                    centerSpaceRadius: 40,
                    sectionsSpace: 2,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildAnimatedNumber('Invested', _totalInvested, primaryColor),
                  _buildAnimatedNumber('Returns', _interestEarned, accentColor),
                ],
              ),
              const SizedBox(height: 16),
              _buildAnimatedNumber('Total Value', _futureValue, primaryColor),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: accentColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.lightbulb_outline, color: accentColor),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getInsight(_futureValue),
                        style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }
}
