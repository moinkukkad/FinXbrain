import 'dart:math' as math;
import 'package:flutter/material.dart';

class TaxSummaryScreen extends StatefulWidget {
  final String selectedRegime; // "old" or "new"
  final double annualIncome;

  const TaxSummaryScreen({
    super.key,
    required this.selectedRegime,
    required this.annualIncome,
  });

  @override
  State<TaxSummaryScreen> createState() => _TaxSummaryScreenState();
}

class _TaxSummaryScreenState extends State<TaxSummaryScreen> {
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

  double _calculateBaseTax(double income, bool isOldRegime) {
    // Exact deductions mapped to UI representations
    double taxable = isOldRegime 
        ? math.max(0, income - 285000) // 150K (80C) + 25K (80D) + 60K (HRA) + 50K (Std Ded)
        : math.max(0, income - 75000); // 75K Std Ded under new regime

    double tax = 0;

    if (isOldRegime) {
      if (taxable > 1000000) { tax += (taxable - 1000000) * 0.30; taxable = 1000000; }
      if (taxable > 500000) { tax += (taxable - 500000) * 0.20; taxable = 500000; }
      if (taxable > 250000) { tax += (taxable - 250000) * 0.05; }
    } else {
      if (taxable > 1500000) { tax += (taxable - 1500000) * 0.30; taxable = 1500000; }
      if (taxable > 1200000) { tax += (taxable - 1200000) * 0.20; taxable = 1200000; }
      if (taxable > 1000000) { tax += (taxable - 1000000) * 0.15; taxable = 1000000; }
      if (taxable > 700000) { tax += (taxable - 700000) * 0.10; taxable = 700000; }
      if (taxable > 300000) { tax += (taxable - 300000) * 0.05; }
    }
    return tax;
  }

  Widget _buildLineItem(ThemeData theme, String label, double amount, {bool isBold = false, bool isGreen = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isBold ? Colors.black87 : Colors.black54,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          _formatIndianCurrency(amount),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isGreen ? const Color(0xFF4CAF7D) : Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderCard(ThemeData theme, double tax, bool isOldRegime) {
    final double lastYearTax = tax * 1.15; // Mock metric from requirements
    final double difference = lastYearTax - tax;
    final bool payingLess = difference >= 0;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E5DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Tax Payable",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.black54, 
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8E5DE),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  isOldRegime ? "Old Regime" : "New Regime",
                  style: const TextStyle(
                    color: Color(0xFF1A3C34),
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _formatIndianCurrency(tax),
            style: theme.textTheme.headlineLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 32),
          
          // Year over Year Comparison Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Vs Last Year", style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
              Row(
                children: [
                  Icon(
                    payingLess ? Icons.arrow_downward : Icons.arrow_upward,
                    size: 14,
                    color: payingLess ? const Color(0xFF4CAF7D) : Colors.redAccent,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    "${_formatIndianCurrency(difference.abs())} ${payingLess ? 'less' : 'more'} than last year",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: payingLess ? const Color(0xFF4CAF7D) : Colors.redAccent,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: tax == 0 ? 0 : (tax / math.max(tax, lastYearTax)),
              backgroundColor: Colors.black12,
              valueColor: AlwaysStoppedAnimation<Color>(
                payingLess ? const Color(0xFF4CAF7D) : Colors.redAccent,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncomeBreakdown(ThemeData theme, double totalIncome) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Income Breakdown",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold, 
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        _buildLineItem(theme, "Gross Salary", widget.annualIncome),
        const SizedBox(height: 12),
        _buildLineItem(theme, "Other Income", 25000), // Mock 25K
        const SizedBox(height: 16),
        const Divider(color: Colors.black12),
        const SizedBox(height: 16),
        _buildLineItem(theme, "Total Income", totalIncome, isBold: true),
      ],
    );
  }

  Widget _buildDeductions(ThemeData theme, bool isOldRegime) {
    if (!isOldRegime) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Deductions Claimed",
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold, 
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.03),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.black54, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "No investment deductions applicable under New Regime.",
                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Deductions Claimed",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold, 
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        _buildLineItem(theme, "80C — Investments", 150000, isGreen: true),
        const SizedBox(height: 12),
        _buildLineItem(theme, "80D — Health Insurance", 25000, isGreen: true),
        const SizedBox(height: 12),
        _buildLineItem(theme, "HRA Exemption", 60000, isGreen: true),
        const SizedBox(height: 12),
        _buildLineItem(theme, "Standard Deduction", 50000, isGreen: true),
        const SizedBox(height: 16),
        const Divider(color: Colors.black12),
        const SizedBox(height: 16),
        _buildLineItem(theme, "Total Deductions", 285000, isBold: true, isGreen: true),
      ],
    );
  }

  Widget _buildComputation(ThemeData theme, double totalIncome, double deductions, double baseTax) {
    final double taxableIncome = math.max(0, totalIncome - deductions);
    final double cess = baseTax * 0.04;
    final double finalTax = baseTax + cess;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Tax Computation",
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold, 
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        _buildLineItem(theme, "Taxable Income", taxableIncome),
        const SizedBox(height: 12),
        _buildLineItem(theme, "Base Tax Computed", baseTax),
        const SizedBox(height: 12),
        _buildLineItem(theme, "Health & Education Cess (4%)", cess),
        const SizedBox(height: 16),
        const Divider(color: Colors.black12),
        const SizedBox(height: 16),
        _buildLineItem(theme, "Final Tax Payable", finalTax, isBold: true),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isOldRegime = widget.selectedRegime.toLowerCase() == 'old';
    
    // Core data mappings
    final double totalIncome = widget.annualIncome + 25000;
    final double deductions = isOldRegime ? 285000 : 75000; 
    
    final double baseTax = _calculateBaseTax(totalIncome, isOldRegime);
    final double finalTax = baseTax + (baseTax * 0.04); // 4% Indian Cess standard

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Tax Summary", style: TextStyle(color: Colors.black87)),
        centerTitle: true,
        actions: [
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: Container(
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
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderCard(theme, finalTax, isOldRegime),
            const SizedBox(height: 48),
            _buildIncomeBreakdown(theme, totalIncome),
            const SizedBox(height: 40),
            _buildDeductions(theme, isOldRegime),
            const SizedBox(height: 40),
            _buildComputation(theme, totalIncome, deductions, baseTax),
            const SizedBox(height: 48), // Padding before edge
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
    builder: (context) => const TaxSummaryScreen(
      selectedRegime: "old", // "old" or "new"
      annualIncome: 1200000.0,
    ),
  ),
);
*/
