import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/budget_provider.dart';
import '../../providers/expense_provider.dart';
import '../../core/theme/app_theme.dart';
import 'minimal_progress_ring.dart';

class BudgetHealthSection extends StatelessWidget {
  const BudgetHealthSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<BudgetProvider, ExpenseProvider>(
      builder: (context, budgetProvider, expenseProvider, _) {
        final budgets = budgetProvider.budgets;
        
        if (budgets.isEmpty) return const SizedBox.shrink();

        final totalBudget = budgets.fold(0.0, (sum, item) => sum + item.monthlyLimit);
        final totalSpent = budgets.fold(0.0, (sum, item) => sum + expenseProvider.getCategorySpent(item.category));
        
        final progress = totalBudget > 0 ? (totalSpent / totalBudget) : 0.0;
        final isOver = progress >= 1.0;
        Color progressColor = AppTheme.success;
        if (isOver) progressColor = AppTheme.danger;
        else if (progress >= 0.8) progressColor = AppTheme.warning;

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Budget Health', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: Colors.black87)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        MinimalProgressRing(
                          progress: progress,
                          color: progressColor,
                          size: 56,
                          strokeWidth: 5,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Total Limit', style: TextStyle(fontWeight: FontWeight.w600, color: Colors.black87, fontSize: 16)),
                              const SizedBox(height: 4),
                              Text('₹${totalSpent.toStringAsFixed(0)} / ₹${totalBudget.toStringAsFixed(0)} spent', style: TextStyle(fontSize: 12, color: Color(0xFF757575), fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
