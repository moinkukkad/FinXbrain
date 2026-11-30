import 'package:flutter/material.dart';
import 'dart:math';

class FearGreedMeter extends StatelessWidget {
  final double score; // 0 to 100

  const FearGreedMeter({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    String label = 'Neutral';
    Color color = Colors.grey;

    if (score <= 25) {
      label = 'Extreme Fear';
      color = const Color(0xFFEF5350);
    } else if (score <= 45) {
      label = 'Fear';
      color = const Color(0xFFFF9800);
    } else if (score <= 55) {
      label = 'Neutral';
      color = const Color(0xFFC9A84C);
    } else if (score <= 75) {
      label = 'Greed';
      color = const Color(0xFF8BC34A);
    } else {
      label = 'Extreme Greed';
      color = const Color(0xFF4CAF50);
    }

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 15,
            offset: const Offset(0, 5),
          )
        ],
      ),
      child: Column(
        children: [
          Text(
            'Market Sentiment',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: const Color(0xFF1A3C34),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 120,
            width: 240,
            child: TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: score),
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              builder: (context, value, child) {
                return CustomPaint(
                  painter: _MeterPainter(value),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A3C34),
                            ),
                          ),
                          Text(
                            label,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Based on volatility, momentum, and volume.',
            style: TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _MeterPainter extends CustomPainter {
  final double score;

  _MeterPainter(this.score);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2;
    final strokeWidth = 16.0;

    final rect = Rect.fromCircle(center: center, radius: radius - strokeWidth / 2);

    // Background track
    final bgPaint = Paint()
      ..color = Colors.grey.shade200
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, pi, pi, false, bgPaint);

    // Score arc
    final sweepAngle = (score / 100) * pi;
    
    // Gradient based on score
    final gradient = SweepGradient(
      center: Alignment.bottomCenter,
      startAngle: pi,
      endAngle: 2 * pi,
      colors: const [
        Color(0xFFEF5350), // Red
        Color(0xFFFF9800), // Orange
        Color(0xFFC9A84C), // Gold
        Color(0xFF8BC34A), // Light Green
        Color(0xFF4CAF50), // Green
      ],
      stops: const [0.0, 0.25, 0.5, 0.75, 1.0],
    );

    final fgPaint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(rect, pi, sweepAngle, false, fgPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
