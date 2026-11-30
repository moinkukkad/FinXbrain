import 'package:flutter/material.dart';
import 'dart:math' as math;

class StockRecoCard extends StatelessWidget {
  final String symbol;
  final String companyName;
  final String action;
  final double profitPotentialPct;
  final double buyRangeMin;
  final double buyRangeMax;
  final double stopLoss;
  final double target;
  final int daysLeft;
  final String analystName;
  final VoidCallback onReadArticle;
  final String riskFit; // "matches" / "higher" / "lower"
  final int confidenceScore;

  const StockRecoCard({
    super.key,
    required this.symbol,
    required this.companyName,
    required this.action,
    required this.profitPotentialPct,
    required this.buyRangeMin,
    required this.buyRangeMax,
    required this.stopLoss,
    required this.target,
    required this.daysLeft,
    required this.analystName,
    required this.onReadArticle,
    required this.riskFit,
    this.confidenceScore = 80,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBuy = action.toUpperCase() == 'BUY';
    final isMatches = riskFit.toLowerCase() == 'matches';
    final isHigher = riskFit.toLowerCase() == 'higher';

    // Fallbacks to standard Material colors for explicit semantic pill/fit colors requested
    final actionColor = isBuy ? Colors.green.shade600 : Colors.red.shade600;
    
    Color riskColor;
    IconData riskIcon;
    String riskLabel;
    
    if (isMatches) {
      riskColor = Colors.green.shade600;
      riskIcon = Icons.check_circle;
      riskLabel = "Matches Risk";
    } else if (isHigher) {
      riskColor = Colors.orange.shade600;
      riskIcon = Icons.warning_rounded;
      riskLabel = "Higher Risk";
    } else {
      riskColor = Colors.blue.shade600;
      riskIcon = Icons.info;
      riskLabel = "Lower Risk";
    }

    Widget buildStat(String label, String value) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontSize: 10,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      );
    }

    return Dismissible(
      key: Key(symbol),
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20.0),
        color: Colors.blue.shade100,
        child: const Icon(Icons.visibility, color: Colors.blue, size: 32),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20.0),
        color: Colors.blue.shade100,
        child: const Icon(Icons.visibility, color: Colors.blue, size: 32),
      ),
      onDismissed: (direction) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$symbol added to Watchlist!')));
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE8E5DE)),
        ),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Top Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              symbol.toUpperCase(),
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            // Mini 7-day sparkline (mock)
                            SizedBox(
                              width: 30,
                              height: 15,
                              child: CustomPaint(
                                painter: _MiniSparklinePainter(
                                  data: isBuy ? [1, 2, 1.5, 3, 2.5, 4, 5] : [5, 4, 4.5, 3, 2.5, 1, 0.5],
                                  color: actionColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                        Text(
                          companyName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Text(
                              "$confidenceScore% Conf",
                              style: TextStyle(
                                color: Colors.blue.shade800,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: actionColor,
                              borderRadius: BorderRadius.circular(100),
                            ),
                            child: Text(
                              action.toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        profitPotentialPct >= 0 
                            ? "+${profitPotentialPct.toStringAsFixed(1)}% Potential"
                            : "${profitPotentialPct.toStringAsFixed(1)}% Potential",
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: profitPotentialPct >= 0 ? Colors.green.shade700 : Colors.red.shade700,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              Divider(color: theme.dividerColor.withValues(alpha: 0.5), height: 1),
              const SizedBox(height: 16),
              
              // Stats Row (4 Columns)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: buildStat('Buy Range', '₹${buyRangeMin.toInt()}-${buyRangeMax.toInt()}'),
                  ),
                  Expanded(
                    flex: 2,
                    child: buildStat('Stop Loss', '₹${stopLoss.toInt()}'),
                  ),
                  Expanded(
                    flex: 2,
                    child: buildStat('Target', '₹${target.toInt()}'),
                  ),
                  Expanded(
                    flex: 2,
                    child: buildStat('Days Left', '$daysLeft'),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              Divider(color: theme.dividerColor.withValues(alpha: 0.5), height: 1),
              const SizedBox(height: 12),
              
              // Bottom Row
              Row(
                children: [
                  // Analyst Name
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.person, size: 14, color: theme.colorScheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            analystName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  
                  // Risk Fit
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(riskIcon, size: 14, color: riskColor),
                      const SizedBox(width: 4),
                      Text(
                        riskLabel,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: riskColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  
                  // Read Article
                  TextButton(
                    onPressed: onReadArticle,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Read Article",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        const SizedBox(width: 2),
                        Icon(Icons.arrow_forward_ios, size: 10, color: theme.colorScheme.primary),
                      ],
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
}

class _MiniSparklinePainter extends CustomPainter {
  final List<double> data;
  final Color color;

  _MiniSparklinePainter({required this.data, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;
    
    final maxVal = data.reduce(math.max);
    final minVal = data.reduce(math.min);
    final range = maxVal - minVal == 0 ? 1 : maxVal - minVal;

    final path = Path();
    final stepX = size.width / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final normalized = (data[i] - minVal) / range;
      final x = i * stepX;
      final y = size.height - (normalized * size.height);
      
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _MiniSparklinePainter oldDelegate) => false;
}

/*
EXAMPLE USAGE:

StockRecoCard(
  symbol: "TATAMOTORS",
  companyName: "Tata Motors Ltd.",
  action: "BUY",
  profitPotentialPct: 15.5,
  buyRangeMin: 980,
  buyRangeMax: 1000,
  stopLoss: 940,
  target: 1150,
  daysLeft: 30,
  analystName: "Rakesh J.",
  riskFit: "matches", // "matches", "higher", "lower"
  onReadArticle: () {
    print("Opening analysis article...");
  },
)
*/
