import 'package:flutter/material.dart';

class InvestmentInsightsWidget extends StatelessWidget {
  const InvestmentInsightsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8E5DE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('The Secret to Wealth', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A))),
              Icon(Icons.tune, color: Colors.purple.shade400, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          const Text('Focus on what you can control. Ignore the noise.', style: TextStyle(color: Color(0xFF757575), fontSize: 13)),
          const SizedBox(height: 24),
          
          _buildInsightSection(
            icon: Icons.volume_off,
            color: Colors.red.shade400,
            title: "What You CAN'T Control (Ignore This)",
            description: "Interest rates, politics, news, and daily market drops. These make scary headlines, but they average out over 10-15 years. You can't predict them, so don't try to.",
            isPositive: false,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Icon(Icons.arrow_downward, color: Color(0xFF757575), size: 16),
            ),
          ),
          _buildInsightSection(
            icon: Icons.gamepad,
            color: Colors.green.shade500,
            title: "What You CAN Control (Focus Here)",
            description: "1. Time: Starting early is your biggest superpower.\n2. Fees: High mutual fund fees secretly eat your money over time.",
            isPositive: true,
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple.shade100)
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.insights, color: Colors.purple, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(color: Color(0xFF334155), fontSize: 13, height: 1.5),
                      children: [
                        TextSpan(text: "The Honest Truth: ", style: TextStyle(fontWeight: FontWeight.bold)),
                        TextSpan(text: "Paying 1% more in fees can cost you 20% of your total wealth over 20 years. Starting 5 years earlier is better than trying to pick the perfect stock. "),
                        TextSpan(text: "Stop worrying about the daily news, and focus on keeping costs low and investing for the long term.", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.purple)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInsightSection({
    required IconData icon,
    required Color color,
    required String title,
    required String description,
    required bool isPositive,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: isPositive ? Colors.green.shade800 : Colors.red.shade800)),
              const SizedBox(height: 4),
              Text(description, style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.4)),
            ],
          ),
        ),
      ],
    );
  }
}
