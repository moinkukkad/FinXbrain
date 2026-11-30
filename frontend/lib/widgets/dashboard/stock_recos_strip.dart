import 'package:flutter/material.dart';
import '../../providers/user_provider.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';

class StockRecosStrip extends StatelessWidget {
  const StockRecosStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final riskTolerance = Provider.of<UserProvider>(context).user?.riskTolerance ?? 'Moderate';

    // Mock data for recommendations
    final recos = [
      {'symbol': 'RELIANCE', 'action': 'BUY', 'target': '3,200', 'upside': '+18.5%'},
      {'symbol': 'INFY', 'action': 'BUY', 'target': '1,650', 'upside': '+12.0%'},
      {'symbol': 'HDFCBANK', 'action': 'SELL', 'target': '1,400', 'upside': '-8.0%'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Text('Top Picks for You', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.grey.shade200, borderRadius: BorderRadius.circular(4)),
                    child: Text('Based on $riskTolerance', style: TextStyle(fontSize: 10, color: Color(0xFF757575), fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              InkWell(
                onTap: () => Navigator.pushNamed(context, '/feed'), // Adjust route as needed
                child: const Text('View all', style: TextStyle(color: Color(0xFF7C6FF0), fontWeight: FontWeight.bold, fontSize: 12)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 160,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: recos.length,
            itemBuilder: (context, index) {
              final r = recos[index];
              final isBuy = r['action'] == 'BUY';
              
              return Container(
                width: 120,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A3C34),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r['symbol']!, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isBuy ? Colors.green.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        r['action']!,
                        style: TextStyle(color: isBuy ? Colors.greenAccent : Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold),
                      ),
                    ),
                    const Spacer(),
                    Text('Target: ₹${r['target']}', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                    const SizedBox(height: 4),
                    Text(
                      r['upside']!,
                      style: TextStyle(color: isBuy ? Colors.greenAccent : Colors.redAccent, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
