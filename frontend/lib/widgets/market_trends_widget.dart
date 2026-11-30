import 'package:flutter/material.dart';
import 'package:yahoo_finance_data_reader/yahoo_finance_data_reader.dart';
import 'package:dio/dio.dart';
import 'dart:math' as math;

class MarketTrendsWidget extends StatefulWidget {
  const MarketTrendsWidget({super.key});

  @override
  State<MarketTrendsWidget> createState() => _MarketTrendsWidgetState();
}

class _MarketTrendsWidgetState extends State<MarketTrendsWidget> {
  bool _isLoading = true;
  double _volatility = 0.0;
  String _volMessage = "Analyzing market variance...";
  String _errorMessage = "";

  @override
  void initState() {
    super.initState();
    _fetchMarketTrend();
  }

  Future<void> _fetchMarketTrend() async {
    try {
      final dio = Dio();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) {
          options.path = 'https://corsproxy.io/?${options.path}';
          return handler.next(options);
        },
      ));
      
      final response = await YahooFinanceDailyReader(dio: dio).getDailyDTOs('^NSEI');
      final data = response.candlesData;
      
      if (data.length < 30) {
        setState(() {
          _errorMessage = "Not enough data";
          _isLoading = false;
        });
        return;
      }

      // Extract closing prices for the last 30 days
      final recentData = data.sublist(data.length - 30);
      List<double> closes = recentData.map((e) => e.close).toList();

      // --- Honest Mathematics: Historical Volatility ---
      // We calculate the standard deviation of daily returns (Real Risk)
      // rather than trying to predict the random walk component (ε).
      
      List<double> dailyReturns = [];
      for (int i = 1; i < closes.length; i++) {
        dailyReturns.add((closes[i] - closes[i - 1]) / closes[i - 1]);
      }

      double sumReturns = dailyReturns.fold(0, (sum, item) => sum + item);
      double avgReturn = sumReturns / dailyReturns.length;

      double sumSquaredDiffs = 0;
      for (double r in dailyReturns) {
        sumSquaredDiffs += math.pow(r - avgReturn, 2);
      }
      
      double variance = sumSquaredDiffs / (dailyReturns.length - 1);
      double dailyStdDev = math.sqrt(variance);
      
      // Annualized Volatility (assuming 252 trading days)
      _volatility = dailyStdDev * math.sqrt(252);

      if (_volatility > 0.25) {
        _volMessage = "High Risk. The market is jumping around a lot. It's hard to guess what will happen tomorrow.";
      } else if (_volatility < 0.12) {
        _volMessage = "Low Risk. The market is very calm right now, making it a safer time for steady investments.";
      } else {
        _volMessage = "Normal Risk. Prices are moving normally. Remember, no one can predict tomorrow's price perfectly.";
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = "Failed to load market data";
          _isLoading = false;
        });
      }
    }
  }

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
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Market Stability Check', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A))),
              Icon(Icons.monitor_heart, color: Colors.blue.shade400, size: 20),
            ],
          ),
          const SizedBox(height: 4),
          const Align(
            alignment: Alignment.centerLeft,
            child: Text('Measuring how risky the market is right now.', style: TextStyle(color: Color(0xFF757575), fontSize: 13)),
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            const SizedBox(height: 100, child: Center(child: CircularProgressIndicator()))
          else if (_errorMessage.isNotEmpty)
            SizedBox(height: 100, child: Center(child: Text(_errorMessage, style: const TextStyle(color: Colors.red))))
          else ...[
            _buildVolatilityGauge(),
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC), 
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200)
              ),
              child: Row(
                children: [
                  const Icon(Icons.psychology, color: Colors.blueGrey, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _volMessage,
                      style: const TextStyle(color: Color(0xFF334155), fontSize: 13, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ]
        ],
      ),
    );
  }

  Widget _buildVolatilityGauge() {
    // Volatility usually ranges 10% to 40% for broad indices. 
    // We normalize this to a 0.0 - 1.0 gauge.
    double score = ((_volatility - 0.05) / 0.35).clamp(0.0, 1.0);
    
    String status = score > 0.6 ? "High Risk" : score > 0.3 ? "Normal Risk" : "Low Risk";
    Color statusColor = score > 0.6 ? const Color(0xFFEF4444) : score > 0.3 ? const Color(0xFFF59E0B) : const Color(0xFF10B981);

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('${(_volatility * 100).toStringAsFixed(1)}%', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 32)),
            const SizedBox(width: 8),
            const Text('Risk Level', style: TextStyle(color: Color(0xFF757575), fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: 150,
          height: 75,
          child: CustomPaint(
            painter: SemiCircleGaugePainter(score: score),
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: statusColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: statusColor.withValues(alpha: 0.3))
          ),
          child: Text(status, style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      ],
    );
  }
}

class SemiCircleGaugePainter extends CustomPainter {
  final double score;

  SemiCircleGaugePainter({required this.score});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;

    final paintBg = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.butt;

    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawArc(rect, math.pi, math.pi, false, paintBg);

    final paintGreen = Paint()..color = const Color(0xFF10B981)..style = PaintingStyle.stroke..strokeWidth = 20;
    final paintOrange = Paint()..color = const Color(0xFFF59E0B)..style = PaintingStyle.stroke..strokeWidth = 20;
    final paintRed = Paint()..color = const Color(0xFFEF4444)..style = PaintingStyle.stroke..strokeWidth = 20;

    canvas.drawArc(rect, math.pi, math.pi / 3, false, paintGreen);
    canvas.drawArc(rect, math.pi + (math.pi / 3), math.pi / 3, false, paintOrange);
    canvas.drawArc(rect, math.pi + (2 * math.pi / 3), math.pi / 3, false, paintRed);

    final needleAngle = math.pi + (score * math.pi);
    final needleLength = radius * 0.8;
    final dx = center.dx + needleLength * math.cos(needleAngle);
    final dy = center.dy + needleLength * math.sin(needleAngle);

    final paintNeedle = Paint()
      ..color = const Color(0xFF0F172A)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, Offset(dx, dy), paintNeedle);

    final paintCenter = Paint()..color = const Color(0xFF0F172A)..style = PaintingStyle.fill;
    canvas.drawCircle(center, 8, paintCenter);
  }

  @override
  bool shouldRepaint(covariant SemiCircleGaugePainter oldDelegate) {
    return oldDelegate.score != score;
  }
}
