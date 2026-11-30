import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../utils/financial_formulas.dart';
import '../../../../models/person_expense.dart';

class SplitExpenseCalculatorWidget extends StatefulWidget {
  const SplitExpenseCalculatorWidget({Key? key}) : super(key: key);

  @override
  State<SplitExpenseCalculatorWidget> createState() => _SplitExpenseCalculatorWidgetState();
}

class _PersonInput {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
}

class _SplitExpenseCalculatorWidgetState extends State<SplitExpenseCalculatorWidget> {
  final List<_PersonInput> _persons = [_PersonInput()];
  List<String> _settlements = [];
  bool _calculated = false;
  double _totalSpend = 0.0;
  double _equalShare = 0.0;

  void _addPerson() {
    setState(() {
      _persons.add(_PersonInput());
      _calculated = false;
    });
  }

  void _calculate() {
    double totalAmount = 0.0;
    List<Map<String, dynamic>> participants = [];

    for (var p in _persons) {
      String name = p.nameController.text.trim();
      if (name.isEmpty) continue;
      double amount = double.tryParse(p.amountController.text) ?? 0.0;
      totalAmount += amount;
      participants.add({'name': name, 'paid': amount});
    }

    if (participants.isEmpty) return;

    double splitAmount = totalAmount / participants.length;
    List<Map<String, dynamic>> debtors = [];
    List<Map<String, dynamic>> creditors = [];

    for (var p in participants) {
      double balance = p['paid'] - splitAmount;
      if (balance < -0.01) {
        debtors.add({'name': p['name'], 'amount': -balance});
      } else if (balance > 0.01) {
        creditors.add({'name': p['name'], 'amount': balance});
      }
    }

    List<String> results = [];
    int i = 0, j = 0;
    while (i < debtors.length && j < creditors.length) {
      double settleAmount = debtors[i]['amount'] < creditors[j]['amount'] 
          ? debtors[i]['amount'] 
          : creditors[j]['amount'];
      
      results.add('${debtors[i]['name']} pays ${creditors[j]['name']} ₹${settleAmount.toStringAsFixed(2)}');
      
      debtors[i]['amount'] -= settleAmount;
      creditors[j]['amount'] -= settleAmount;
      
      if (debtors[i]['amount'] < 0.01) i++;
      if (creditors[j]['amount'] < 0.01) j++;
    }

    if (results.isEmpty) {
      results.add('All expenses are settled!');
    }

    setState(() {
      _totalSpend = totalAmount;
      _equalShare = splitAmount;
      _settlements = results;
      _calculated = true;
    });
  }

  void _copySettlements() {
    if (_settlements.isEmpty) return;
    String text = _settlements.join('\n');
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settlements copied to clipboard!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ..._persons.map((p) => Padding(
          padding: const EdgeInsets.only(bottom: 8.0),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: p.nameController,
                  decoration: const InputDecoration(labelText: 'Person Name'),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                flex: 1,
                child: TextField(
                  controller: p.amountController,
                  decoration: const InputDecoration(labelText: 'Amount Paid (₹)'),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        )),
        const SizedBox(height: 16),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFC9A84C),
            side: const BorderSide(color: Color(0xFFC9A84C)),
          ),
          onPressed: _addPerson,
          child: const Text('Add Person'),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1A3C34),
          ),
          onPressed: _calculate,
          child: const Text('Calculate Split', style: TextStyle(color: Colors.white)),
        ),
        const SizedBox(height: 24),
        if (_calculated)
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0.0, end: 1.0),
            duration: const Duration(milliseconds: 500),
            builder: (context, value, child) {
              return Opacity(
                opacity: value,
                child: Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFFC9A84C).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Total Spend', style: TextStyle(color: Color(0xFF757575), fontSize: 12)),
                                    Text('₹${_totalSpend.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A3C34))),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    const Text('Equal Share', style: TextStyle(color: Color(0xFF757575), fontSize: 12)),
                                    Text('₹${_equalShare.toStringAsFixed(2)} / person', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A3C34))),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Settlements',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A3C34),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._settlements.map((s) => Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text('• $s'),
                          )),
                          const SizedBox(height: 16),
                          Center(
                            child: TextButton.icon(
                              onPressed: _copySettlements,
                              icon: const Icon(Icons.copy, color: Color(0xFFC9A84C)),
                              label: const Text(
                                'Copy Settlement',
                                style: TextStyle(color: Color(0xFFC9A84C)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}
