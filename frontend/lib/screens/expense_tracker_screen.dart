import '../utils/formatters.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/user_provider.dart';
import '../providers/expense_provider.dart';
import '../models/expense_model.dart';
import '../utils/warning_manager.dart';
import '../widgets/expenses_breakdown_chart.dart';
import '../widgets/custom_event_calendar.dart';

class ExpenseTrackerScreen extends StatefulWidget {
  const ExpenseTrackerScreen({super.key});

  @override
  State<ExpenseTrackerScreen> createState() => _ExpenseTrackerScreenState();
}

class _ExpenseTrackerScreenState extends State<ExpenseTrackerScreen> with SingleTickerProviderStateMixin {
  String _selectedCategoryFilter = 'All';
  String _sortBy = 'Date';
  DateTime _selectedMonth = DateTime.now();
  late AnimationController _animController;

  final List<String> _categories = ['All', 'Food', 'Rent', 'Transport', 'Shopping', 'Health', 'Others'];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ExpenseProvider>(context, listen: false).loadExpenses();
      _animController.forward(from: 0.0);
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _showAddEditExpenseSheet({ExpenseModel? existingExpense, String? preselectedCategory}) {
    final amountController = TextEditingController(text: existingExpense?.amount.toString() ?? '');
    final noteController = TextEditingController(text: existingExpense?.note ?? '');
    String selectedCategory = existingExpense?.category ?? preselectedCategory ?? 'Food';
    DateTime selectedDate = existingExpense?.date ?? DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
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
                      const SizedBox(height: 16),
                      Text(existingExpense == null ? 'ADD EXPENSE' : 'EDIT EXPENSE', 
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF757575))),
                      const SizedBox(height: 16),
                      TextField(
                        controller: amountController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Amount (₹)', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedCategory,
                        items: _categories.where((c) => c != 'All').map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
                        onChanged: (val) => setState(() => selectedCategory = val!),
                        decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 16),
                      ListTile(
                        shape: RoundedRectangleBorder(side: const BorderSide(color: Color(0xFF757575)), borderRadius: BorderRadius.circular(4)),
                        title: Text('Date: ${DateFormat.yMMMd().format(selectedDate)}'),
                        trailing: const Icon(Icons.calendar_today),
                        onTap: () async {
                          final expenseProvider = Provider.of<ExpenseProvider>(context, listen: false);
                          final expenseDates = expenseProvider.expenses.map((e) => e.date).toSet();
                          
                          var date = await showDialog<DateTime>(
                            context: context,
                            builder: (ctx) => CustomEventCalendar(
                              initialDate: selectedDate,
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                              eventDates: expenseDates,
                              markerColor: const Color(0xFFC9A84C), // Gold dot
                            ),
                          );
                          if (date != null) setState(() => selectedDate = date);
                        },
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: noteController,
                        decoration: const InputDecoration(labelText: 'Note (Optional)', border: OutlineInputBorder()),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: () async {
                          HapticFeedback.lightImpact();
                          if (amountController.text.isNotEmpty) {
                            double amt = double.tryParse(amountController.text) ?? 0;
                            if (amt <= 0) {
                              WarningManager.showCategoryAlert(context, 'Please enter a valid amount greater than 0');
                              return;
                            }
                            
                            try {
                              final provider = Provider.of<ExpenseProvider>(context, listen: false);
                              final userProvider = Provider.of<UserProvider>(context, listen: false);
                              double income = userProvider.user?.monthlyIncome ?? 0;

                              if (existingExpense == null) {
                                // Monetization UX: Soft Paywall
                                if (provider.expenses.length >= 30) {
                                  Navigator.pop(context); // Close sheet
                                  _showPaywallDialog(context);
                                  return;
                                }

                                await provider.addExpense(ExpenseModel(id: '', category: selectedCategory, amount: amt, date: selectedDate, note: noteController.text));
                                if (context.mounted) WarningManager.showSuccess(context, 'Expense added successfully');
                                
                                if (income > 0 && amt > income * 0.5) {
                                  int percent = ((amt / income) * 100).toInt();
                                  if (context.mounted) WarningManager.showCategoryAlert(context, '⚠️ Large expense detected — ₹$amt is $percent% of your income');
                                }
                              } else {
                                await provider.deleteExpense(existingExpense.id);
                                await provider.addExpense(ExpenseModel(id: '', category: selectedCategory, amount: amt, date: selectedDate, note: noteController.text));
                                if (context.mounted) WarningManager.showSuccess(context, 'Expense updated successfully');
                              }
                              if (context.mounted) {
                                Navigator.pop(context);
                                _animController.forward(from: 0.0);
                              }
                            } catch (e) {
                              if (context.mounted) WarningManager.showGlobalAlert(context, 'Error saving expense: $e');
                            }
                          } else {
                            WarningManager.showCategoryAlert(context, 'Please enter an expense amount');
                          }
                        },
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                        child: Text(existingExpense == null ? 'SAVE EXPENSE' : 'UPDATE EXPENSE'),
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

  void _showQuickAddSheet() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Quick Add Expense', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8.0,
                runSpacing: 8.0,
                children: _categories.where((c) => c != 'All').map((cat) {
                  return ActionChip(
                    avatar: CircleAvatar(backgroundColor: _getCategoryColor(cat), child: Icon(_getCategoryIcon(cat), size: 12, color: Colors.white)),
                    label: Text(cat),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showAddEditExpenseSheet(preselectedCategory: cat);
                    },
                  );
                }).toList(),
              )
            ],
          ),
        );
      }
    );
  }

  void _showPaywallDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(Icons.workspace_premium_rounded, color: Colors.amber.shade600, size: 28),
            const SizedBox(width: 8),
            const Text('Upgrade to Pro'),
          ],
        ),
        content: const Text(
          "You've reached the free limit of 30 expenses per month. Upgrade to FinAdvisor Premium for unlimited expense logging and advanced AI insights.",
          style: TextStyle(height: 1.5),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Maybe Later', style: TextStyle(color: Color(0xFF757575))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushNamed(context, '/premium');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('View Premium Plans', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(ExpenseModel exp) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Expense?'),
        content: const Text('Are you sure you want to delete this expense?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await Provider.of<ExpenseProvider>(context, listen: false).deleteExpense(exp.id);
              if (mounted) WarningManager.showSuccess(context, 'Expense deleted');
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
      default: return Icons.attach_money;
    }
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case 'Food': return Colors.orange;
      case 'Rent': return Colors.blue;
      case 'Transport': return Colors.green;
      case 'Shopping': return Colors.purple;
      case 'Health': return Colors.red;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    
    var filteredExpenses = provider.expenses.where((exp) {
      bool dateMatch = exp.date.year == _selectedMonth.year && exp.date.month == _selectedMonth.month && exp.date.day == _selectedMonth.day;
      bool catMatch = _selectedCategoryFilter == 'All' || exp.category == _selectedCategoryFilter;
      return dateMatch && catMatch;
    }).toList();

    if (_sortBy == 'Date') {
      filteredExpenses.sort((a, b) => b.date.compareTo(a.date));
    } else {
      filteredExpenses.sort((a, b) => b.amount.compareTo(a.amount));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1A3C34)),
        title: const Text('Expenses', style: TextStyle(color: Color(0xFF1A3C34), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month, color: Color(0xFF1A3C34)),
            onPressed: () async {
              final expenseDates = provider.expenses.map((e) => e.date).toSet();
              var date = await showDialog<DateTime>(
                context: context,
                builder: (ctx) => CustomEventCalendar(
                  initialDate: _selectedMonth,
                  firstDate: DateTime(2000),
                  lastDate: DateTime.now(),
                  eventDates: expenseDates,
                  markerColor: const Color(0xFFC9A84C),
                ),
              );
              if (date != null) setState(() => _selectedMonth = date);
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (val) => setState(() => _sortBy = val),
            itemBuilder: (ctx) => [
              const PopupMenuItem(value: 'Date', child: Text('Sort by Date')),
              const PopupMenuItem(value: 'Amount', child: Text('Sort by Amount')),
            ],
          )
        ],
      ),
      body: Column(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeOut,
            builder: (context, value, child) {
              return Transform.scale(
                scale: value,
                child: Opacity(
                  opacity: value,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                    child: ExpensesBreakdownChart(expenses: filteredExpenses),
                  ),
                ),
              );
            }
          ),
          SizedBox(
            height: 50,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _categories.length,
              itemBuilder: (ctx, index) {
                String cat = _categories[index];
                return TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: Duration(milliseconds: 300 + (index * 100)),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Transform.translate(
                      offset: Offset(50 * (1 - value), 0),
                      child: Opacity(
                        opacity: value,
                        child: Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: FilterChip(
                            label: Text(cat),
                            selected: _selectedCategoryFilter == cat,
                            onSelected: (selected) {
                              if (selected) {
                                setState(() => _selectedCategoryFilter = cat);
                                _animController.forward(from: 0.0);
                              }
                            },
                          ),
                        ),
                      ),
                    );
                  }
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: filteredExpenses.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: const Color(0xFF7C6FF0).withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.local_cafe_rounded, size: 64, color: Color(0xFF7C6FF0)),
                    ),
                    const SizedBox(height: 24),
                    const Text('No expenses yet!', style: TextStyle(color: Color(0xFF1E293B), fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Track your daily spending to reach your goals.', style: TextStyle(color: Color(0xFFA0AEC0), fontSize: 13)),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _showAddEditExpenseSheet,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A3C34),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Log Your First Expense', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              )
            : _buildGroupedExpenseList(filteredExpenses),
          )
        ],
      ),
      floatingActionButton: GestureDetector(
        onLongPress: _showQuickAddSheet,
        child: FloatingActionButton(
          backgroundColor: const Color(0xFF1A3C34),
          shape: const CircleBorder(),
          onPressed: () {
            HapticFeedback.lightImpact();
            _showAddEditExpenseSheet();
          },
          child: const Icon(Icons.add, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildGroupedExpenseList(List<ExpenseModel> expenses) {
    if (_sortBy == 'Amount') {
      return _buildFlatList(expenses); // Just flat list if sorting by amount
    }

    // Group by Date
    Map<String, List<ExpenseModel>> grouped = {};
    for (var exp in expenses) {
      String dateStr = DateFormat('yyyy-MM-dd').format(exp.date);
      if (!grouped.containsKey(dateStr)) grouped[dateStr] = [];
      grouped[dateStr]!.add(exp);
    }

    // Sort dates descending
    var sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: sortedDates.length,
      itemBuilder: (ctx, index) {
        String dateStr = sortedDates[index];
        List<ExpenseModel> dailyExpenses = grouped[dateStr]!;
        DateTime date = DateTime.parse(dateStr);

        // Daily total
        double dailyTotal = dailyExpenses.fold(0.0, (sum, exp) => sum + exp.amount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _getRelativeDateString(date),
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700, fontSize: 14),
                  ),
                  Text(
                    AppFormatters.formatINR(dailyTotal),
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey.shade700, fontSize: 14),
                  ),
                ],
              ),
            ),
            ...dailyExpenses.map((exp) => _buildExpenseItem(exp, dailyExpenses.indexOf(exp))),
          ],
        );
      },
    );
  }

  Widget _buildFlatList(List<ExpenseModel> expenses) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 80),
      itemCount: expenses.length,
      itemBuilder: (ctx, index) {
        return _buildExpenseItem(expenses[index], index);
      },
    );
  }

  Widget _buildExpenseItem(ExpenseModel exp, int index) {
    return TweenAnimationBuilder<double>(
      key: Key(exp.id),
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 300 + (index * 50).clamp(0, 500)),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 50 * (1 - value)),
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Dismissible(
        key: Key(exp.id),
        background: Container(
          color: Colors.blueAccent,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 20),
          child: const Icon(Icons.edit, color: Colors.white),
        ),
        secondaryBackground: Container(
          color: Colors.redAccent,
          alignment: Alignment.centerRight,
          padding: const EdgeInsets.only(right: 20),
          child: const Icon(Icons.delete, color: Colors.white),
        ),
        confirmDismiss: (direction) async {
          if (direction == DismissDirection.endToStart) {
            _confirmDelete(exp);
            return false;
          } else {
            _showAddEditExpenseSheet(existingExpense: exp);
            return false;
          }
        },
        child: Card(
          elevation: 0,
          color: Colors.transparent,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.zero,
            side: BorderSide.none,
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            leading: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getCategoryColor(exp.category).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(_getCategoryIcon(exp.category), color: _getCategoryColor(exp.category)),
            ),
            title: Text(exp.category, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: exp.note.isNotEmpty ? Text(exp.note, maxLines: 1, overflow: TextOverflow.ellipsis) : null,
            trailing: Text(
              '-${AppFormatters.formatINR(exp.amount)}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
            ),
          ),
        ),
      ),
    );
  }

  String _getRelativeDateString(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final targetDate = DateTime(date.year, date.month, date.day);

    if (targetDate == today) return 'Today';
    if (targetDate == yesterday) return 'Yesterday';
    return DateFormat('EEE, MMM d').format(date);
  }
}
