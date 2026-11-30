import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../../utils/financial_formulas.dart';

class EmiCalculatorWidget extends StatefulWidget {
  const EmiCalculatorWidget({Key? key}) : super(key: key);

  @override
  _EmiCalculatorWidgetState createState() => _EmiCalculatorWidgetState();
}

class _EmiCalculatorWidgetState extends State<EmiCalculatorWidget> {
  final TextEditingController _principalController = TextEditingController(text: "1000000");
  final TextEditingController _rateController = TextEditingController(text: "8.5");
  final TextEditingController _yearsController = TextEditingController(text: "20");
  final TextEditingController _prepaymentController = TextEditingController();

  double _emi = 0.0;
  double _totalInterest = 0.0;
  double _totalPayment = 0.0;
  double _principal = 0.0;
  
  double _savedInterest = 0.0;
  int _monthsSaved = 0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  void _calculate() {
    final principal = double.tryParse(_principalController.text) ?? 0.0;
    final rate = double.tryParse(_rateController.text) ?? 0.0;
    final years = int.tryParse(_yearsController.text) ?? 0;
    final prepayment = double.tryParse(_prepaymentController.text) ?? 0.0;

    final result = FinancialFormulas.calculateEMI(principal, rate, years);

    setState(() {
      _principal = principal;
      _emi = result['emi'] ?? 0.0;
      _totalInterest = result['totalInterest'] ?? 0.0;
      _totalPayment = result['totalPayment'] ?? 0.0;
      _savedInterest = 0.0;
      _monthsSaved = 0;

      // Prepayment Hack Logic
      if (prepayment > 0 && _emi > 0) {
        double monthlyRate = (rate / 100) / 12;
        double currentPrincipal = principal;
        double newMonthlyPayment = _emi + prepayment;
        
        double newTotalInterest = 0.0;
        int newMonths = 0;
        
        while (currentPrincipal > 0 && newMonths < 1200) {
            double interestThisMonth = currentPrincipal * monthlyRate;
            double principalThisMonth = newMonthlyPayment - interestThisMonth;
            
            if (principalThisMonth > currentPrincipal) {
                principalThisMonth = currentPrincipal;
                newTotalInterest += interestThisMonth;
                newMonths++;
                break;
            }
            
            newTotalInterest += interestThisMonth;
            currentPrincipal -= principalThisMonth;
            newMonths++;
        }
        
        if (newTotalInterest < _totalInterest) {
            _savedInterest = _totalInterest - newTotalInterest;
            _monthsSaved = (years * 12) - newMonths;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF1A3C34);
    const accentColor = Color(0xFFC9A84C);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _principalController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(labelText: 'Loan Amount (Principal)', border: OutlineInputBorder()),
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
            decoration: const InputDecoration(labelText: 'Loan Tenure (Years)', border: OutlineInputBorder()),
            onChanged: (_) => _calculate(),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _prepaymentController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
                labelText: 'Optional: Monthly Prepayment (₹)', 
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.rocket_launch, color: accentColor),
            ),
            onChanged: (_) => _calculate(),
          ),
          const SizedBox(height: 32),
          Text(
            'Monthly EMI',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: _emi),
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
          if (_savedInterest > 0) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: accentColor),
                ),
                child: Column(
                  children: [
                    const Text(
                      "THE PREPAYMENT HACK", 
                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor, fontSize: 12, letterSpacing: 1.2)
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "By prepaying just ₹${_prepaymentController.text} extra every month, you will finish your loan ${(_monthsSaved / 12).toStringAsFixed(1)} years early and save ₹${_savedInterest.toStringAsFixed(0)} in interest!",
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: primaryColor, fontSize: 15, height: 1.4, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 32),
          if (_totalPayment > 0)
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                  sections: [
                    PieChartSectionData(
                      color: primaryColor,
                      value: _principal,
                      title: 'Principal',
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    PieChartSectionData(
                      color: accentColor,
                      value: _totalInterest,
                      title: 'Interest',
                      radius: 50,
                      titleStyle: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 32),
          _buildResultRow('Total Principal', _principal),
          _buildResultRow('Total Interest', _totalInterest),
          _buildResultRow('Total Payment', _totalPayment),
        ],
      ),
    );
  }

  Widget _buildResultRow(String label, double value) {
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
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              );
            },
          ),
        ],
      ),
    );
  }
}
