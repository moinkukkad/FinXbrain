import 'package:flutter/material.dart';
import '../../../../utils/financial_formulas.dart';

class CompoundInterestCalculatorWidget extends StatefulWidget {
  const CompoundInterestCalculatorWidget({Key? key}) : super(key: key);

  @override
  _CompoundInterestCalculatorWidgetState createState() => _CompoundInterestCalculatorWidgetState();
}

class _CompoundInterestCalculatorWidgetState extends State<CompoundInterestCalculatorWidget> {
  final TextEditingController _principalController = TextEditingController(text: "100000");
  final TextEditingController _rateController = TextEditingController(text: "12");
  final TextEditingController _yearsController = TextEditingController(text: "10");

  String _selectedFrequency = 'Yearly';
  final List<String> _frequencies = ['Yearly', 'Half-Yearly', 'Quarterly', 'Monthly', 'Daily'];

  double _principal = 0.0;
  double _maturityAmount = 0.0;
  double _interestEarned = 0.0;
  double _costOfDelay = 0.0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _calculate() {
    final principal = double.tryParse(_principalController.text) ?? 0.0;
    final rate = double.tryParse(_rateController.text) ?? 0.0;
    final years = int.tryParse(_yearsController.text) ?? 0;

    final result = FinancialFormulas.calculateCompoundInterest(
      principal, rate, years, _selectedFrequency
    );
    
    double cost = 0.0;
    if (years > 3 && principal > 0 && rate > 0) {
        final delayedResult = FinancialFormulas.calculateCompoundInterest(
            principal, rate, years - 3, _selectedFrequency
        );
        cost = (result['maturityAmount'] ?? 0.0) - (delayedResult['maturityAmount'] ?? 0.0);
    }

    setState(() {
      _principal = result['principal'] ?? 0.0;
      _maturityAmount = result['maturityAmount'] ?? 0.0;
      _interestEarned = result['interestEarned'] ?? 0.0;
      _costOfDelay = cost;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1A3C34);
    const accentColor = Color(0xFFC9A84C);
    const dangerColor = Color(0xFFEF5350);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _principalController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Initial Principal Amount', border: OutlineInputBorder()),
            onChanged: (_) => _calculate(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _rateController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Annual Interest Rate (%)', border: OutlineInputBorder()),
            onChanged: (_) => _calculate(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _yearsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Time Period (Years)', border: OutlineInputBorder()),
            onChanged: (_) => _calculate(),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedFrequency,
            items: _frequencies.map((String freq) {
              return DropdownMenuItem<String>(
                value: freq,
                child: Text(freq),
              );
            }).toList(),
            decoration: const InputDecoration(labelText: 'Compounding Frequency', border: OutlineInputBorder()),
            onChanged: (String? newValue) {
              if (newValue != null) {
                setState(() {
                  _selectedFrequency = newValue;
                });
                _calculate();
              }
            },
          ),
          const SizedBox(height: 32),
          Text(
            'Maturity Amount',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _maturityAmount),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, child) {
              return Text(
                '₹${value.toStringAsFixed(2)}',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              );
            },
          ),
          
          if (_costOfDelay > 0) ...[
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: dangerColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: dangerColor.withValues(alpha: 0.5)),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.warning_amber_rounded, color: dangerColor),
                        const SizedBox(width: 8),
                        Text(
                          "THE COST OF DELAY", 
                          style: TextStyle(fontWeight: FontWeight.bold, color: dangerColor, fontSize: 12, letterSpacing: 1.2)
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "If you wait just 3 years to start investing, you will lose out on ₹${_costOfDelay.toStringAsFixed(0)} of compound growth. Start today.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14, height: 1.4, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
          ],
          
          const SizedBox(height: 32),
          _buildResultRow('Principal Amount', _principal),
          _buildResultRow('Total Interest Earned', _interestEarned, color: accentColor),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, double value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: value),
            duration: const Duration(milliseconds: 500),
            builder: (context, val, child) {
              return Text(
                '₹${val.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: 16, 
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
