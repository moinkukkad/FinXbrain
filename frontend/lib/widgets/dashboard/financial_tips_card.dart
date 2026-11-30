import 'package:flutter/material.dart';

class FinancialTipsCard extends StatelessWidget {
  const FinancialTipsCard({super.key});

  final List<String> _tips = const [
    "The 80/20 rule: 80% of your wealth comes from 20% of your investments. Focus on your winners.",
    "Pay yourself first: set aside savings the moment income arrives, not what is left over.",
    "The 1% rule: improve your savings rate by just 1% every 6 months — it compounds dramatically.",
    "Cancel subscriptions you have not used in 30 days. Most people waste ₹2,000-5,000/month on these.",
    "Index funds beat 90% of actively managed funds over 10+ year periods.",
    "Emergency fund first: 6 months of expenses before any investment.",
    "Automate your SIP — money you never see, you never spend.",
    "Tax harvesting: sell loss-making investments before March 31 to offset gains."
  ];

  @override
  Widget build(BuildContext context) {
    final dayOfYear = _getDayOfYear(DateTime.now());
    final tipIndex = dayOfYear % _tips.length;
    final todayTip = _tips[tipIndex];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Smart Money Moves 💡', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              border: const Border(
                left: BorderSide(color: Color(0xFF1A3C34), width: 4),
                top: BorderSide(color: Color(0xFFE8E5DE)),
                right: BorderSide(color: Color(0xFFE8E5DE)),
                bottom: BorderSide(color: Color(0xFFE8E5DE)),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.format_quote_rounded, color: Colors.amber, size: 32),
                    InkWell(
                      onTap: () {
                        // TODO: share tip text using share_plus
                      },
                      child: const Icon(Icons.share_rounded, color: Color(0xFF757575), size: 20),
                    )
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  todayTip,
                  style: const TextStyle(fontSize: 14, height: 1.5, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 12),
                Text('Next tip tomorrow', style: TextStyle(fontSize: 10, color: Color(0xFF757575))),
              ],
            ),
          )
        ],
      ),
    );
  }

  int _getDayOfYear(DateTime date) {
    return int.parse(date.difference(DateTime(date.year, 1, 1)).inDays.toString());
  }
}
