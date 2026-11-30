import 'dart:math' as math;
import 'package:flutter/material.dart';

class TaxRegimeScreen extends StatefulWidget {
  final double annualIncome;
  final Function(String regime) onRegimeSelected;

  const TaxRegimeScreen({
    super.key,
    required this.annualIncome,
    required this.onRegimeSelected,
  });

  @override
  State<TaxRegimeScreen> createState() => _TaxRegimeScreenState();
}

class _TaxRegimeScreenState extends State<TaxRegimeScreen> {

  double _calculateOldRegimeTax(double income) {
    double taxable = math.max(0, income - 150000); // Apply standard 80C mock deduction
    double tax = 0;
    
    if (taxable > 1000000) {
      tax += (taxable - 1000000) * 0.30;
      taxable = 1000000;
    }
    if (taxable > 500000) {
      tax += (taxable - 500000) * 0.20;
      taxable = 500000;
    }
    if (taxable > 250000) {
      tax += (taxable - 250000) * 0.05;
    }
    return tax;
  }

  double _calculateNewRegimeTax(double income) {
    double taxable = math.max(0, income - 75000); // Apply Standard Deduction mock
    double tax = 0;

    if (taxable > 1500000) {
      tax += (taxable - 1500000) * 0.30;
      taxable = 1500000;
    }
    if (taxable > 1200000) {
      tax += (taxable - 1200000) * 0.20;
      taxable = 1200000;
    }
    if (taxable > 1000000) {
      tax += (taxable - 1000000) * 0.15;
      taxable = 1000000;
    }
    if (taxable > 700000) {
      tax += (taxable - 700000) * 0.10;
      taxable = 700000;
    }
    if (taxable > 300000) {
      tax += (taxable - 300000) * 0.05;
    }
    return tax;
  }

  String _formatIndianCurrency(double amount) {
    String numStr = amount.toInt().abs().toString();
    if (numStr.length <= 3) return '${amount < 0 ? '-' : ''}₹$numStr';

    String lastThree = numStr.substring(numStr.length - 3);
    String otherNumbers = numStr.substring(0, numStr.length - 3);

    String result = "";
    int count = 0;
    for (int i = otherNumbers.length - 1; i >= 0; i--) {
      result = otherNumbers[i] + result;
      count++;
      if (count % 2 == 0 && i != 0) {
        result = ',$result';
      }
    }
    String prefix = amount < 0 ? '-₹' : '₹';
    return '$prefix$result,$lastThree';
  }

  void _confirmSelection(String regime) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.info_outline, size: 48, color: Colors.blueAccent),
                const SizedBox(height: 16),
                Text(
                  "Confirm $regime",
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Are you sure you want to select the $regime? This will be used for all your tax planning calculations.",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.black54),
                ),
                const SizedBox(height: 32),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          side: const BorderSide(color: Colors.black12),
                        ),
                        child: const Text("Cancel", style: TextStyle(color: Colors.black87)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context); // Close sheet
                          // TODO: POST /tax/regime/select API
                          widget.onRegimeSelected(regime);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF1A3C34),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: const Text("Confirm", style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRegimeCard(
    ThemeData theme, {
    required String title,
    required IconData icon,
    required List<String> benefits,
    required double taxPayable,
    required bool isRecommended,
    required VoidCallback onSelect,
    required bool isNewRegime,
  }) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRecommended ? const Color(0xFF1A3C34) : const Color(0xFFE8E5DE),
            width: isRecommended ? 2.0 : 1.0,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icon + Title Row
                  Row(
                    children: [
                      Icon(icon, size: 24, color: Colors.black87),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  // Iterated Benefits List
                  ...benefits.map((b) => Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.check_circle, size: 14, color: Color(0xFF1A3C34)),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                b,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: Colors.black87,
                                  fontSize: 11,
                                  height: 1.3,
                                ),
                              ),
                            ),
                          ],
                        ),
                      )),
                  
                  const Spacer(), // Drives content down perfectly because of IntrinsicHeight on the parent Row
                  const SizedBox(height: 16),
                  
                  // Tax Payable Block
                  Text(
                    "Tax Payable",
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatIndianCurrency(taxPayable),
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Submission Button Style Switch
                  SizedBox(
                    width: double.infinity,
                    child: isNewRegime
                        ? ElevatedButton(
                            onPressed: onSelect,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1A3C34),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text("Select New", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          )
                        : OutlinedButton(
                            onPressed: onSelect,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.black,
                              side: const BorderSide(color: Colors.black26),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text("Select Old", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                  ),
                ],
              ),
            ),
            
            // Dynamic Recommended Badge
            if (isRecommended)
              Positioned(
                top: -1,
                right: -1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF1A3C34),
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(8),
                    ),
                  ),
                  child: const Text(
                    "Recommended",
                    style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavingsBanner(ThemeData theme, double difference, String betterRegime) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A3C34),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              "You save ${_formatIndianCurrency(difference)} under $betterRegime",
              style: theme.textTheme.titleMedium?.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Live compute taxes during build based on user's annualIncome prop
    final double oldTax = _calculateOldRegimeTax(widget.annualIncome);
    final double newTax = _calculateNewRegimeTax(widget.annualIncome);

    final bool isOldBetter = oldTax < newTax;
    final double difference = (oldTax - newTax).abs();
    final String betterRegime = isOldBetter ? "Old Regime" : "New Regime";

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4), // Light cream theme applied
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Tax Planning", style: TextStyle(color: Colors.black87)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // SECTION 1: HEADER
            Text(
              "Choose your Tax Regime",
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Based on your income of ${_formatIndianCurrency(widget.annualIncome)}",
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    "FY 2024-25",
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 32),

            // SECTION 2: REGIME CARDS
            // IntrinsicHeight forces both expanded columns to stretch perfectly equal in height
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _buildRegimeCard(
                    theme,
                    title: "Old Regime",
                    icon: Icons.account_balance,
                    benefits: [
                      "80C deductions up to ₹1.5L",
                      "HRA exemption available",
                      "80D medical deductions",
                      "Home loan interest benefit"
                    ],
                    taxPayable: oldTax,
                    isRecommended: isOldBetter,
                    isNewRegime: false,
                    onSelect: () => _confirmSelection("Old Regime"),
                  ),
                  const SizedBox(width: 12),
                  _buildRegimeCard(
                    theme,
                    title: "New Regime",
                    icon: Icons.auto_awesome,
                    benefits: [
                      "Lower tax rates",
                      "No investment proof needed",
                      "Standard deduction ₹75,000",
                      "Simpler filing process"
                    ],
                    taxPayable: newTax,
                    isRecommended: !isOldBetter,
                    isNewRegime: true,
                    onSelect: () => _confirmSelection("New Regime"),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 32),

            // SECTION 3: SAVINGS BANNER (Only shows if there is a difference)
            if (difference > 0)
              _buildSavingsBanner(theme, difference, betterRegime),
            
            const SizedBox(height: 32),

            // SECTION 4: DISCLAIMER
            Center(
              child: Text(
                "Tax calculations are indicative. Consult a tax advisor for accurate filing.",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.black45,
                  height: 1.4,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            
            const SizedBox(height: 48), // Padding before bottom edge
          ],
        ),
      ),
    );
  }
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => TaxRegimeScreen(
      annualIncome: 1200000.0,
      onRegimeSelected: (String regime) {
        print("User committed to: $regime");
        // Proceed to next step or dashboard
      },
    ),
  ),
);
*/
