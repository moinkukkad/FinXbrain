import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';

class LoanScreen extends StatelessWidget {
  const LoanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Credit Cards & Loans'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF7C3AED)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.credit_score_rounded, color: Colors.white, size: 48),
                const SizedBox(height: 16),
                const Text('Check Pre-Approved Offers', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('Get instantly approved for top-tier credit cards and personal loans based on your financial health score.', style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(height: 32),
          const Text('Top Credit Cards', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildOfferCard(
            context,
            'HDFC Regalia Gold',
            'Best for Travel & Lifestyle',
            'Up to 15,000 bonus reward points',
            Icons.flight_takeoff,
            Colors.indigo,
          ),
          _buildOfferCard(
            context,
            'SBI SimplyCLICK',
            'Best for Online Shopping',
            '10x rewards on Amazon & BookMyShow',
            Icons.shopping_bag,
            Colors.blue,
          ),
          const SizedBox(height: 24),
          const Text('Instant Personal Loans', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          _buildOfferCard(
            context,
            'Navi Cash Loan',
            'Zero processing fees',
            'Up to ₹20 Lakhs in 5 minutes',
            Icons.account_balance,
            Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget _buildOfferCard(BuildContext context, String title, String subtitle, String benefit, IconData icon, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: AppTheme.cardShadow,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: color.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 28),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: const TextStyle(fontWeight: FontWeight.w600, color: Colors.black87)),
              const SizedBox(height: 4),
              Text(benefit, style: TextStyle(fontSize: 12, color: Color(0xFF757575))),
            ],
          ),
        ),
        trailing: ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Redirecting to partner site...')));
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: color,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text('Apply'),
        ),
      ),
    );
  }
}
