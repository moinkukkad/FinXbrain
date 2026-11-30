import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/formatters.dart';
import '../providers/budget_provider.dart';
import '../providers/expense_provider.dart';
import '../models/budget_model.dart';
import '../utils/warning_manager.dart';
import '../core/theme/app_theme.dart';

class BudgetPlannerScreen extends StatefulWidget {
  const BudgetPlannerScreen({super.key});

  @override
  State<BudgetPlannerScreen> createState() => _BudgetPlannerScreenState();
}

class _BudgetPlannerScreenState extends State<BudgetPlannerScreen> {
  final List<String> _categories = ['Food', 'Rent', 'Transport', 'Shopping', 'Health', 'Entertainment', 'Others'];
  bool _hasShownWarnings = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<BudgetProvider>(context, listen: false).loadBudgets();
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
    });
  }

  void _showAddBudgetSheet() {
    final limitController = TextEditingController();
    String selectedCategory = 'Food';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.5,
          maxChildSize: 0.9,
          minChildSize: 0.4,
          builder: (_, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, top: 8, left: 16, right: 16),
              child: StatefulBuilder(
                builder: (BuildContext context, StateSetter setState) {
                  return ListView(
                    controller: scrollController,
                    children: [
                      Center(
                        child: Container(
                          width: 40, height: 4,
                          decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                        )
                      ),
                      const SizedBox(height: 24),
                      const Text('Set Category Budget', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 24),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                        onChanged: (val) => setState(() => selectedCategory = val!),
                        decoration: InputDecoration(
                          labelText: 'Category', 
                          border: OutlineInputBorder(borderRadius: AppTheme.radiusMedium),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                        ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: limitController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                        decoration: InputDecoration(
                          labelText: 'Monthly Limit', 
                          prefixText: '₹ ',
                          border: OutlineInputBorder(borderRadius: AppTheme.radiusMedium),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20)
                        ),
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: () async {
                          if (limitController.text.isNotEmpty) {
                            double limit = double.tryParse(limitController.text) ?? 0;
                            if (limit <= 0) {
                              WarningManager.showCategoryAlert(context, 'Please enter a valid limit greater than 0');
                              return;
                            }
                            
                            try {
                              var now = DateTime.now();
                              await Provider.of<BudgetProvider>(context, listen: false).addBudget(
                                BudgetModel(id: '', category: selectedCategory, monthlyLimit: limit, month: now.month, year: now.year)
                              );
                              if (context.mounted) {
                                WarningManager.showSuccess(context, 'Budget saved successfully');
                                Navigator.pop(context);
                              }
                            } catch (e) {
                              if (context.mounted) {
                                WarningManager.showGlobalAlert(context, 'Error saving budget: $e');
                              }
                            }
                          } else {
                            WarningManager.showCategoryAlert(context, 'Please enter a monthly limit');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          backgroundColor: Theme.of(context).primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
                          elevation: 0,
                        ),
                        child: const Text('SAVE BUDGET', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      ),
                    ],
                  );
                }
              ),
            );
          }
        );
      }
    );
  }

  void _confirmDelete(BudgetModel budget) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
        title: const Text('Delete Budget?'),
        content: const Text('Are you sure you want to delete this budget?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final navContext = context;
              await Provider.of<BudgetProvider>(context, listen: false).deleteBudget(budget.id);
              if (!navContext.mounted) return;
              WarningManager.showSuccess(navContext, 'Budget deleted');
            },
            child: const Text('DELETE', style: TextStyle(color: Colors.red)),
          ),
        ],
      )
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Food': return Icons.restaurant;
      case 'Rent': return Icons.home;
      case 'Transport': return Icons.directions_car;
      case 'Shopping': return Icons.shopping_bag;
      case 'Health': return Icons.medical_services;
      case 'Entertainment': return Icons.movie;
      default: return Icons.category;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food': return Colors.orange;
      case 'Rent': return Colors.blue;
      case 'Transport': return Colors.green;
      case 'Shopping': return Colors.purple;
      case 'Health': return Colors.red;
      case 'Entertainment': return Colors.teal;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgets = Provider.of<BudgetProvider>(context).budgets;
    final expenses = Provider.of<ExpenseProvider>(context).expenses;
    var now = DateTime.now();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_hasShownWarnings && budgets.isNotEmpty) {
        bool showedWarning = false;
        for (var budget in budgets) {
          double spent = expenses.where((e) => e.category == budget.category && e.date.year == now.year && e.date.month == now.month).fold(0, (sum, item) => sum + item.amount);
          if (spent > budget.monthlyLimit) {
            WarningManager.showCategoryAlert(context, '🚨 Budget exceeded for ${budget.category}!');
            showedWarning = true;
          }
        }
        if (showedWarning) _hasShownWarnings = true;
      }
    });

    double totalBudget = budgets.fold(0.0, (sum, b) => sum + b.monthlyLimit);
    double totalSpent = 0.0;
    for (var budget in budgets) {
      totalSpent += expenses.where((e) => 
        e.category == budget.category && 
        e.date.year == now.year && 
        e.date.month == now.month
      ).fold(0.0, (sum, item) => sum + item.amount);
    }

    double overallProgress = totalBudget > 0 ? totalSpent / totalBudget : 0;
    Color overallColor = overallProgress > 0.9 ? Colors.redAccent : overallProgress >= 0.7 ? Colors.orangeAccent : Theme.of(context).primaryColor;

    return Scaffold(
      appBar: AppBar(title: const Text('Budget Planner')),
      body: budgets.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/empty_budget.png', width: 150, errorBuilder: (c, e, s) => Icon(Icons.pie_chart_outline, size: 100, color: Colors.teal[200])),
                const SizedBox(height: 16),
                Text('No budgets set', style: TextStyle(color: Color(0xFF757575), fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('Tap + to add your first budget category', style: TextStyle(color: Color(0xFF757575))),
              ],
            ),
          )
        : CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: const Duration(milliseconds: 600),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, child) {
                    return Transform.scale(
                      scale: 0.95 + (0.05 * val),
                      child: Opacity(
                        opacity: val,
                        child: Container(
                          margin: const EdgeInsets.all(16),
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color ?? Colors.white,
                            borderRadius: AppTheme.radiusLarge,
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 15, offset: const Offset(0, 5))],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Overall Monthly Budget', style: TextStyle(fontSize: 14, color: Color(0xFF757575), fontWeight: FontWeight.bold)),
                              const SizedBox(height: 8),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(AppFormatters.formatINR(totalSpent), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800)),
                                  const SizedBox(width: 8),
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 6),
                                    child: Text('of ${AppFormatters.formatINR(totalBudget)}', style: TextStyle(fontSize: 16, color: Color(0xFF757575), fontWeight: FontWeight.w600)),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              TweenAnimationBuilder<double>(
                                tween: Tween(begin: 0, end: overallProgress.clamp(0.0, 1.0)),
                                duration: const Duration(milliseconds: 1200),
                                curve: Curves.easeOutExpo,
                                builder: (context, value, child) {
                                  return ClipRRect(
                                    borderRadius: AppTheme.radiusSmall,
                                    child: LinearProgressIndicator(
                                      value: value,
                                      minHeight: 12,
                                      backgroundColor: Colors.grey.shade200,
                                      color: overallColor,
                                    ),
                                  );
                                }
                              ),
                              const SizedBox(height: 12),
                              Text('${(overallProgress * 100).toStringAsFixed(1)}% used this month', style: TextStyle(fontSize: 14, color: overallColor, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                      ),
                    );
                  }
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, i) {
                      final budget = budgets[i];
                      double spent = expenses.where((e) => 
                        e.category == budget.category && 
                        e.date.year == now.year && 
                        e.date.month == now.month
                      ).fold(0, (sum, item) => sum + item.amount);

                      double progress = budget.monthlyLimit > 0 ? spent / budget.monthlyLimit : 0;
                      double remaining = budget.monthlyLimit - spent;
                      
                      Color progressColor = progress > 0.9 ? Colors.redAccent : progress >= 0.7 ? Colors.orangeAccent : Colors.green;

                      return TweenAnimationBuilder<double>(
                        key: Key(budget.id),
                        tween: Tween(begin: 0, end: 1),
                        duration: Duration(milliseconds: 500 + (i * 100)),
                        curve: Curves.easeOutCubic,
                        builder: (context, val, child) {
                          return Transform.translate(
                            offset: Offset(0, 20 * (1 - val)), 
                            child: Opacity(opacity: val, child: child)
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardTheme.color ?? Colors.white,
                            borderRadius: AppTheme.radiusLarge,
                            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))],
                            border: Border.all(color: Colors.grey.shade100)
                          ),
                          child: InkWell(
                            onLongPress: () => _confirmDelete(budget),
                            borderRadius: AppTheme.radiusLarge,
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: _getCategoryColor(budget.category).withValues(alpha: 0.15),
                                          borderRadius: AppTheme.radiusMedium,
                                        ),
                                        child: Icon(_getCategoryIcon(budget.category), size: 24, color: _getCategoryColor(budget.category)),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(budget.category, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                            const SizedBox(height: 4),
                                            Text(remaining < 0 ? 'Overspent by ${AppFormatters.formatINR(remaining.abs())}' : '${AppFormatters.formatINR(remaining)} left', 
                                              style: TextStyle(color: remaining < 0 ? Colors.redAccent : Color(0xFF757575), fontWeight: FontWeight.w600, fontSize: 13)),
                                          ],
                                        ),
                                      ),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(AppFormatters.formatINR(spent), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                          const SizedBox(height: 4),
                                          Text('of ${AppFormatters.formatINR(budget.monthlyLimit)}', style: TextStyle(color: Color(0xFF757575), fontSize: 12)),
                                        ],
                                      )
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  TweenAnimationBuilder<double>(
                                    tween: Tween(begin: 0, end: progress > 1 ? 1 : progress),
                                    duration: const Duration(milliseconds: 1200),
                                    curve: Curves.easeOutExpo,
                                    builder: (context, value, child) {
                                      return ClipRRect(
                                        borderRadius: AppTheme.radiusSmall,
                                        child: LinearProgressIndicator(
                                          value: value,
                                          minHeight: 8,
                                          backgroundColor: Colors.grey.shade100,
                                          color: progressColor,
                                        ),
                                      );
                                    }
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                    childCount: budgets.length,
                  ),
                ),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 80)),
            ],
          ),
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        onPressed: _showAddBudgetSheet,
        child: const Icon(Icons.add),
      ),
    );
  }
}
