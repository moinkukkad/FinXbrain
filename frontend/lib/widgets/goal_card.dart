import '../utils/formatters.dart';
import 'package:flutter/material.dart';
import '../models/goal_model.dart';

String formatTimeRemaining(DateTime deadline) {
  final int daysRemaining = deadline.difference(DateTime.now()).inDays;
  if (daysRemaining < 0) return 'Overdue';
  if (daysRemaining <= 31) {
    return '$daysRemaining days left';
  } else if (daysRemaining <= 365) {
    return '${(daysRemaining / 30).floor()} months left';
  } else {
    int years = (daysRemaining / 365).floor();
    int months = ((daysRemaining % 365) / 30).floor();
    if (months == 0) return '$years years left';
    return '$years years $months months left';
  }
}

class GoalCard extends StatelessWidget {
  final GoalModel goal;
  final VoidCallback? onDelete;
  final bool isAI;
  final VoidCallback? onAcceptAI;
  final VoidCallback? onDismissAI;
  final bool isCompleted;
  final Function(double)? onAddFunds;

  const GoalCard({
    super.key,
    required this.goal,
    this.onDelete,
    this.isAI = false,
    this.onAcceptAI,
    this.onDismissAI,
    this.isCompleted = false,
    this.onAddFunds,
  });

  Future<bool?> _showDeleteConfirmation(BuildContext context) {
    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: const Color(0xFFF8F7F4),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Remove ${goal.name}?', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF888888), fontSize: 15)),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete', style: TextStyle(color: Color(0xFFC0392B), fontSize: 15, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isAI) {
      return _buildAICard(context);
    }

    double progress = goal.targetAmount > 0 ? goal.currentAmount / goal.targetAmount : 0;
    if (progress > 1) progress = 1.0;

    Widget cardContent = Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                goal.name,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: isCompleted ? const Color(0xFF888888) : const Color(0xFF1A1A1A),
                  decoration: isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              if (isCompleted)
                const Text('Completed', style: TextStyle(fontSize: 10, color: Color(0xFF1A3C34), fontWeight: FontWeight.bold))
              else
                SizedBox(
                  width: 32,
                  height: 32,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        backgroundColor: const Color(0xFFF8F7F4),
                        color: const Color(0xFF1A3C34),
                        strokeWidth: 3,
                      ),
                      Text('${(progress * 100).toInt()}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF1A1A1A))),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${AppFormatters.formatINR(goal.currentAmount)} / ${AppFormatters.formatINR(goal.targetAmount)}',
                style: TextStyle(fontSize: 12, color: isCompleted ? const Color(0xFFBBBBBB) : const Color(0xFF888888)),
              ),
              if (!isCompleted)
                Text(
                  formatTimeRemaining(goal.deadline),
                  style: const TextStyle(fontSize: 10, color: Color(0xFF888888)),
                ),
            ],
          ),
        ],
      ),
    );

    if (isCompleted) {
      return Opacity(opacity: 0.6, child: cardContent);
    }

    return Dismissible(
      key: Key(goal.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (direction) => _showDeleteConfirmation(context),
      onDismissed: (direction) {
        if (onDelete != null) onDelete!();
      },
      background: Container(
        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFDECEA),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete_outline, color: Color(0xFFC0392B)),
      ),
      child: GestureDetector(
        onTap: () => _showAddFundsDialog(context),
        onLongPress: () async {
          final confirm = await _showDeleteConfirmation(context);
          if (confirm == true && onDelete != null) {
            onDelete!();
          }
        },
        child: cardContent,
      ),
    );
  }

  void _showAddFundsDialog(BuildContext context) {
    if (isCompleted || isAI) return;
    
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
                  // Wait, I need access to Provider here, but I don't have the import!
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
        // We will pass the call to an optional onAddFunds callback.
        if (onAddFunds != null) {
          onAddFunds!(addedAmount);
        }
      }
    });
  }

  Widget _buildAICard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: const Color(0xFFE8E5DE),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('AI SUGGESTION', style: TextStyle(fontSize: 9, color: Color(0xFFC9A84C), letterSpacing: 0.08, fontWeight: FontWeight.bold)),
              GestureDetector(
                onTap: onDismissAI,
                child: const Icon(Icons.close, size: 16, color: Color(0xFF888888)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(goal.name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
          const SizedBox(height: 4),
          Text('Suggested target: ${AppFormatters.formatINR(goal.targetAmount)}', style: const TextStyle(fontSize: 12, color: Color(0xFF888888))),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: onAcceptAI,
              style: TextButton.styleFrom(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              child: const Text('Set Goal', style: TextStyle(color: Color(0xFF1A1A1A), fontSize: 13, fontWeight: FontWeight.w500)),
            ),
          ),
        ],
      ),
    );
  }
}
