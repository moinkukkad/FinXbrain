import 'package:flutter/material.dart';
import 'widgets/sip_calculator.dart';
import 'widgets/lumpsum_calculator.dart';
import 'widgets/emi_calculator.dart';
import 'widgets/compound_interest_calculator.dart';
import 'widgets/split_expense_calculator.dart';

class CalculatorHubScreen extends StatefulWidget {
  const CalculatorHubScreen({super.key});

  @override
  State<CalculatorHubScreen> createState() => _CalculatorHubScreenState();
}

class _CalculatorHubScreenState extends State<CalculatorHubScreen> {
  String _selectedCalculator = 'SIP Calculator';

  final List<String> _calculators = [
    'SIP Calculator',
    'Lumpsum Calculator',
    'EMI Calculator',
    'Compound Interest Calculator',
    'Split Expense Calculator',
  ];

  Widget _buildSelectedCalculator() {
    switch (_selectedCalculator) {
      case 'SIP Calculator':
        return const SipCalculatorWidget(key: ValueKey('sip'));
      case 'Lumpsum Calculator':
        return const LumpsumCalculatorWidget(key: ValueKey('lump'));
      case 'EMI Calculator':
        return const EmiCalculatorWidget(key: ValueKey('emi'));
      case 'Compound Interest Calculator':
        return const CompoundInterestCalculatorWidget(key: ValueKey('ci'));
      case 'Split Expense Calculator':
        return const SplitExpenseCalculatorWidget(key: ValueKey('split'));
      default:
        return const SipCalculatorWidget(key: ValueKey('sip'));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1A3C34)),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Financial Calculators', style: TextStyle(color: Color(0xFF1A3C34), fontWeight: FontWeight.bold, fontSize: 20)),
            Text('Plan smarter with powerful financial tools.', style: TextStyle(color: const Color(0xFF1A3C34).withValues(alpha: 0.7), fontSize: 12)),
          ],
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4)),
                ],
                border: Border.all(color: const Color(0xFFE0E0E0)),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedCalculator,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xFF1A3C34)),
                  style: const TextStyle(color: Color(0xFF1A3C34), fontSize: 16, fontWeight: FontWeight.bold),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedCalculator = newValue;
                      });
                    }
                  },
                  items: _calculators.map<DropdownMenuItem<String>>((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(value),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 400),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.05),
                      end: Offset.zero,
                    ).animate(animation),
                    child: child,
                  ),
                );
              },
              child: _buildSelectedCalculator(),
            ),
          ),
        ],
      ),
    );
  }
}
