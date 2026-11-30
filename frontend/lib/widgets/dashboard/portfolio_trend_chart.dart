import 'package:flutter/material.dart';

class PortfolioTrendChart extends StatelessWidget {
  final List<double> data;
  final Color color;
  final double height;

  const PortfolioTrendChart({
    super.key,
    required this.data,
    required this.color,
    this.height = 80,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return SizedBox(height: height);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _TrendPainter(
          data: data,
          lineColor: color,
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  final List<double> data;
  final Color lineColor;

  _TrendPainter({required this.data, required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3.0
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          lineColor.withValues(alpha: 0.3),
          lineColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    final minVal = data.reduce((a, b) => a < b ? a : b);
    final maxVal = data.reduce((a, b) => a > b ? a : b);
    final range = maxVal - minVal == 0 ? 1.0 : maxVal - minVal;

    final path = Path();
    final fillPath = Path();

    final stepX = size.width / (data.length - 1);

    for (var i = 0; i < data.length; i++) {
      final normalizedY = 1 - ((data[i] - minVal) / range);
      final x = i * stepX;
      // Leave a tiny bit of padding at top and bottom so the stroke doesn't clip
      final y = 4 + normalizedY * (size.height - 8);

      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        final prevX = (i - 1) * stepX;
        final prevNormalizedY = 1 - ((data[i - 1] - minVal) / range);
        final prevY = 4 + prevNormalizedY * (size.height - 8);

        final controlPointX = prevX + (x - prevX) / 2;
        
        path.cubicTo(controlPointX, prevY, controlPointX, y, x, y);
        fillPath.cubicTo(controlPointX, prevY, controlPointX, y, x, y);
      }
    }

    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrendPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.lineColor != lineColor;
  }
}
