import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/goal_provider.dart';
import '../../models/goal_model.dart';
import '../../core/theme/app_theme.dart';
import 'minimal_progress_ring.dart';

class GoalSnapshotSection extends StatelessWidget {
  const GoalSnapshotSection({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<GoalProvider>(
      builder: (context, goalProvider, _) {
        final goals = goalProvider.goals;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Your Goals', style: Theme.of(context).textTheme.titleMedium),
                  InkWell(
                    onTap: () => Navigator.pushNamed(context, '/goals'),
                    child: Text('View all', style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (goals.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: InkWell(
                  onTap: () => Navigator.pushNamed(context, '/goals'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: const BoxDecoration(color: Colors.transparent),
                    child: Text('+ Add your first goal', style: Theme.of(context).textTheme.labelSmall),
                  ),
                ),
              )
            else
              SizedBox(
                height: 80,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  scrollDirection: Axis.horizontal,
                  itemCount: goals.length,
                  separatorBuilder: (context, index) => const SizedBox(width: 16),
                  itemBuilder: (context, index) => _buildBentoBox(context, goals[index]),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBentoBox(BuildContext context, GoalModel goal) {
    final progress = goal.targetAmount > 0 ? (goal.currentAmount / goal.targetAmount).clamp(0.0, 1.0) : 0.0;
    
    return GestureDetector(
      onTap: () => _showAddFundsDialog(context, goal),
      child: Container(
        width: 240,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            MinimalProgressRing(
              progress: progress,
              color: Theme.of(context).colorScheme.primary,
              size: 44,
              strokeWidth: 4,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    goal.name, 
                    style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.textPrimary), 
                    maxLines: 1, 
                    overflow: TextOverflow.ellipsis
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Target: ₹${goal.targetAmount.toStringAsFixed(0)}',
                    style: const TextStyle(color: Color(0xFF757575), fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddFundsDialog(BuildContext context, GoalModel goal) {
    if (goal.currentAmount >= goal.targetAmount && goal.targetAmount > 0) return;
    
    final TextEditingController amountController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFFF8F7F4),
        title: Text('Add Funds to ${goal.name}', style: const TextStyle(fontSize: 18, color: Color(0xFF1A1A1A))),
        content: TextField(
          controller: amountController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            labelText: 'Amount (₹)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF888888))),
          ),
          TextButton(
            onPressed: () {
              final amountStr = amountController.text;
              if (amountStr.isNotEmpty) {
                final amount = double.tryParse(amountStr);
                if (amount != null && amount > 0) {
                  Navigator.pop(ctx, amount);
                }
              }
            },
            child: const Text('Add', style: TextStyle(color: Color(0xFF1A3C34), fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    ).then((addedAmount) {
      if (addedAmount != null && addedAmount is double) {
        final updatedGoal = goal.copyWith(currentAmount: goal.currentAmount + addedAmount);
        context.read<GoalProvider>().updateGoal(updatedGoal);
      }
    });
  }
}
