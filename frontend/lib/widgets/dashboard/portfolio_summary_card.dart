import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/user_provider.dart';
import '../../providers/expense_provider.dart';
import '../../core/theme/app_theme.dart';

class PortfolioSummaryCard extends StatelessWidget {
  const PortfolioSummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = Provider.of<UserProvider>(context).user;
    final totalExpense = Provider.of<ExpenseProvider>(context).getTotalSpent();
    
    final income = user?.monthlyIncome ?? 0.0;
    final savings = income - totalExpense;
    final isPositive = savings >= 0;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: const BoxDecoration(
          color: Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Net Savings", style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: savings.abs()),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return Text(
                  "${isPositive ? '+' : '-'}₹${value.toStringAsFixed(0)}",
                  style: theme.textTheme.displayLarge?.copyWith(
                    color: isPositive ? AppTheme.success : AppTheme.danger,
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: AppTheme.success.withValues(alpha: 0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_downward_rounded, size: 14, color: AppTheme.success),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Income", style: theme.textTheme.labelSmall?.copyWith(color: const Color(0xFF757575))),
                              Text("₹${income.toStringAsFixed(0)}", style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 10),
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(color: AppTheme.danger.withValues(alpha: 0.1), shape: BoxShape.circle),
                          child: const Icon(Icons.arrow_upward_rounded, size: 14, color: AppTheme.danger),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("Expense", style: theme.textTheme.labelSmall?.copyWith(color: const Color(0xFF757575))),
                              Text("₹${totalExpense.abs().toStringAsFixed(0)}", style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
