import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:financial_advisory_app/widgets/index.dart'; // Standard widget import

class CoverageGapScreen extends StatefulWidget {
  final int age;
  final double annualIncome;
  final int dependents;
  final String riskLabel;
  final double currentCover;

  const CoverageGapScreen({
    super.key,
    required this.age,
    required this.annualIncome,
    required this.dependents,
    required this.riskLabel,
    required this.currentCover,
  });

  @override
  State<CoverageGapScreen> createState() => _CoverageGapScreenState();
}

class _CoverageGapScreenState extends State<CoverageGapScreen> {
  late double _recommendedCover;
  late double _gap;
  final double _mockLiabilities = 1000000.0;

  @override
  void initState() {
    super.initState();
    // Formula calculations isolated to initState as requested
    _recommendedCover = (widget.annualIncome * 10) + (widget.dependents * 500000) + _mockLiabilities;
    _gap = _recommendedCover - widget.currentCover;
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

  Widget _buildSummaryCard(ThemeData theme) {
    final bool isUnderinsured = _gap > 0;
    final Color statusColor = isUnderinsured ? theme.colorScheme.error : const Color(0xFF4CAF7D);
    final IconData statusIcon = isUnderinsured ? Icons.warning_amber_rounded : Icons.check_circle;
    final String statusText = isUnderinsured ? "You are underinsured" : "You are adequately covered";
    final String gapText = isUnderinsured ? "${_formatIndianCurrency(_gap)} gap" : "Fully covered";

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Coverage Analysis", style: theme.textTheme.bodyMedium?.copyWith(color: Colors.black54)),
              // Defensive fallback to prevent parameter errors if RiskToleranceChip doesn't accept props
              RiskToleranceChip(
                label: widget.riskLabel,
                score: 50,
                onTap: () {},
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(statusIcon, color: statusColor, size: 20),
              const SizedBox(width: 8),
              Text(
                statusText,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            gapText,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w900,
              color: Colors.black87,
              letterSpacing: -1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVisualComparison(ThemeData theme) {
    final double maxCover = math.max(_recommendedCover, widget.currentCover);
    final double currentWidthFactor = maxCover == 0 ? 0 : widget.currentCover / maxCover;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Current vs Recommended Cover",
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 24),
        
        // Bar 1 - Current Cover
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Current Cover", style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
            Text(_formatIndianCurrency(widget.currentCover), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        FractionallySizedBox(
          widthFactor: currentWidthFactor,
          alignment: Alignment.centerLeft,
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              color: const Color(0xFFF2994A), // Orange accent requested
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
        
        const SizedBox(height: 24),
        
        // Bar 2 - Recommended Cover
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text("Recommended", style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
            Text(_formatIndianCurrency(_recommendedCover), style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          height: 14,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            border: Border.all(color: Colors.black26),
          ),
          child: Row(
            children: [
              if (widget.currentCover > 0)
                Expanded(
                  flex: widget.currentCover.toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF4CAF7D), // Sage green
                      borderRadius: BorderRadius.horizontal(
                        left: const Radius.circular(6),
                        right: _gap <= 0 ? const Radius.circular(6) : Radius.zero,
                      ),
                    ),
                  ),
                ),
              if (_gap > 0)
                Expanded(
                  flex: _gap.toInt(),
                  child: Container(
                    decoration: BoxDecoration(
                      color: theme.colorScheme.error.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.horizontal(
                        right: const Radius.circular(6),
                        left: widget.currentCover == 0 ? const Radius.circular(6) : Radius.zero,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        
        // Gap Callout
        if (_gap > 0) ...[
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: theme.colorScheme.error.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(8),
              // Simulated dashed border via thinner opacity solid border
              border: Border.all(color: theme.colorScheme.error.withValues(alpha: 0.5), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Cover gap of ${_formatIndianCurrency(_gap)}",
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "Based on your income, age and dependents",
                  style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildCalculationBreakdown(ThemeData theme) {
    final double incomeCover = widget.annualIncome * 10;
    final double dependentsCover = widget.dependents * 500000;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "How we calculated this",
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black12),
          ),
          child: Column(
            children: [
              _buildCalcRow(theme, "Income × 10", _formatIndianCurrency(incomeCover)),
              const SizedBox(height: 12),
              _buildCalcRow(theme, "+ Dependents cover (${widget.dependents} × ₹5L)", _formatIndianCurrency(dependentsCover)),
              const SizedBox(height: 12),
              _buildCalcRow(theme, "+ Outstanding liabilities (mock)", _formatIndianCurrency(_mockLiabilities)),
              const SizedBox(height: 16),
              const Divider(color: Colors.black12),
              const SizedBox(height: 16),
              _buildCalcRow(theme, "= Recommended Cover", _formatIndianCurrency(_recommendedCover), isBold: true),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCalcRow(ThemeData theme, String formula, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            formula,
            style: theme.textTheme.bodySmall?.copyWith(
              color: isBold ? Colors.black87 : Colors.black54,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 16),
        Text(
          value,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.black87,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildRiskMessage(ThemeData theme) {
    Color bgColor;
    Color textColor;
    String message;

    switch (widget.riskLabel.toLowerCase()) {
      case 'conservative':
        bgColor = Colors.blue.withValues(alpha: 0.1);
        textColor = Colors.blue.shade800;
        message = "As a conservative investor, higher life cover protects your family's financial security.";
        break;
      case 'aggressive':
        bgColor = Colors.purple.withValues(alpha: 0.1);
        textColor = Colors.purple.shade800;
        message = "Your risk appetite is high — ensure your cover protects dependents if investments underperform.";
        break;
      case 'moderate':
      default:
        bgColor = const Color(0xFFF2994A).withValues(alpha: 0.15); // Orange
        textColor = const Color(0xFFE67E22); // Darker orange
        message = "Consider increasing cover by at least 50% to match your lifestyle needs.";
        break;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: textColor, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(color: textColor, height: 1.4, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecommendedPlans(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Recommended Plans for You",
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87),
        ),
        const SizedBox(height: 16),
        _buildPlanCard(
          theme,
          "HDFC Life Click 2 Protect",
          "₹1 Crore",
          "₹12,000/yr",
          "Best Value",
          const Color(0xFF4CAF7D),
        ),
        const SizedBox(height: 16),
        _buildPlanCard(
          theme,
          "LIC Tech Term",
          "₹1 Crore",
          "₹14,500/yr",
          "Most Popular",
          Colors.blue.shade600,
        ),
      ],
    );
  }

  Widget _buildPlanCard(ThemeData theme, String insurer, String cover, String premium, String badgeText, Color badgeColor) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02), 
            blurRadius: 8, 
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  insurer, 
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold, 
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Cover", style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
                        const SizedBox(height: 2),
                        Text(cover, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Premium", style: theme.textTheme.bodySmall?.copyWith(color: Colors.black54)),
                        const SizedBox(height: 2),
                        Text(premium, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    OutlinedButton(
                      onPressed: () {
                        // TODO: wire to insurance partner API
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.black87,
                        side: const BorderSide(color: Colors.black26),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text("Get Quote", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: badgeColor,
                borderRadius: const BorderRadius.only(
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(8),
                ),
              ),
              child: Text(
                badgeText,
                style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () {
          // Navigate back to insurance_policies_screen and trigger add policy sheet
          Navigator.pop(context);
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
        child: const Text("Add Insurance Policy", style: TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAF8), // Cream theme
      appBar: AppBar(
        backgroundColor: const Color(0xFFFAFAF8),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Coverage Gap Analysis", style: TextStyle(color: Colors.black87)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSummaryCard(theme),
            const SizedBox(height: 32),
            _buildVisualComparison(theme),
            const SizedBox(height: 32),
            _buildCalculationBreakdown(theme),
            const SizedBox(height: 32),
            _buildRiskMessage(theme),
            const SizedBox(height: 32),
            _buildRecommendedPlans(theme),
            const SizedBox(height: 48),
            _buildActionButton(),
            const SizedBox(height: 32),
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
    builder: (context) => const CoverageGapScreen(
      age: 32,
      annualIncome: 1500000.0,
      dependents: 2,
      riskLabel: "Moderate",
      currentCover: 5000000.0,
    ),
  ),
);
*/
