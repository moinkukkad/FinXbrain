import 'package:flutter/material.dart';

class QuickActionsRow extends StatelessWidget {
  const QuickActionsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          _buildActionItem(context, Icons.pie_chart_rounded, 'Portfolio', '/portfolio', const Color(0xFF8B5CF6)),
          const SizedBox(width: 16),
          _buildActionItem(context, Icons.account_balance_wallet_rounded, 'Budget', '/budget', const Color(0xFF10B981)),
          const SizedBox(width: 16),
          _buildActionItem(context, Icons.flag_rounded, 'Goals', '/goals', const Color(0xFF3B82F6)),
          const SizedBox(width: 16),
          _buildActionItem(context, Icons.smart_toy_rounded, 'AI Advisor', '/insights', const Color(0xFFD946EF)),
          const SizedBox(width: 16),
          _buildActionItem(context, Icons.calculate_rounded, 'SIP Calc', '/sip', Colors.deepPurple),
          const SizedBox(width: 16),
          _buildActionItem(context, Icons.receipt_long_rounded, 'Tax', '/tax', Colors.orange),
        ],
      ),
    );
  }

  Widget _buildActionItem(BuildContext context, IconData icon, String label, String route, Color color) {
    return InkWell(
      onTap: () {
        if (route == '/insights') {
          // If already inside main wrapper, might need to change bottom nav index. 
          // Assuming standard push for now as per instructions.
          Navigator.pushNamed(context, route);
        } else {
          Navigator.pushNamed(context, route);
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(color: color.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.black87),
          ),
        ],
      ),
    );
  }
}
