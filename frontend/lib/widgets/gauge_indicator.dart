import 'dart:math' as math;
import 'package:flutter/material.dart';

class GaugeIndicator extends StatelessWidget {
  final double value; // 0.0 to 1.0
  final String label;
  final String minLabel;
  final String maxLabel;
  final double size;

  const GaugeIndicator({
    super.key,
    required this.value,
    required this.label,
    required this.minLabel,
    required this.maxLabel,
    this.size = 160,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strokeWidth = size * 0.12;
    final bottomSpace = (strokeWidth / 2) + 56; // Space for stroke cap overflow and text
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size,
          height: (size / 2) + bottomSpace,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // Gauge Arc and Needle
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: CustomPaint(
                  size: Size(size, size / 2),
                  painter: _GaugePainter(
                    value: value,
                    minColor: Colors.red.shade500,
                    midColor: Colors.orange.shade500,
                    maxColor: Colors.green.shade500,
                    needleColor: theme.colorScheme.onSurface,
                    backgroundColor: theme.scaffoldBackgroundColor,
                    strokeWidth: strokeWidth,
                  ),
                ),
              ),
              
              // Min Label
              Positioned(
                top: (size / 2) + (strokeWidth / 2) + 8,
                left: 0,
                child: Text(
                  minLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              // Max Label
              Positioned(
                top: (size / 2) + (strokeWidth / 2) + 8,
                right: 0,
                child: Text(
                  maxLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              
              // Center Labels (Verdict & Score)
              Positioned(
                top: (size / 2) + (strokeWidth / 2) + 8,
                left: 0,
                right: 0,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      (value * 100).toInt().toString(),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GaugePainter extends CustomPainter {
  final double value; 
  final Color minColor;
  final Color midColor;
  final Color maxColor;
  final Color needleColor;
  final Color backgroundColor;
  final double strokeWidth;

  _GaugePainter({
    required this.value,
    required this.minColor,
    required this.midColor,
    required this.maxColor,
    required this.needleColor,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Define the bounding rect for the full circle.
    // Height is size.height * 2 because we only draw the top half.
    final rect = Rect.fromLTWH(
      strokeWidth / 2, 
      strokeWidth / 2, 
      size.width - strokeWidth, 
      (size.height * 2) - strokeWidth
    );

    // Gradient mapped to perfectly align with our math.pi to 2*math.pi arc.
    final gradient = SweepGradient(
      colors: [minColor, midColor, maxColor],
      stops: const [0.0, 0.25, 0.5], 
      transform: const GradientRotation(math.pi),
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..shader = gradient.createShader(rect);

    // Draw the 180-degree arc
    canvas.drawArc(rect, math.pi, math.pi, false, paint);

    // Draw the Needle
    final center = Offset(size.width / 2, size.height);
    final radius = size.width / 2 - strokeWidth;
    
    final clampedValue = value.clamp(0.0, 1.0);
    final angle = math.pi + (clampedValue * math.pi);

    final needlePaint = Paint()
      ..color = needleColor
      ..style = PaintingStyle.fill;
      
    final needleLength = radius * 0.95;
    final needleBaseWidth = size.width * 0.06;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    // Needle path pointing along the local X axis
    final path = Path()
      ..moveTo(needleLength, 0) // Tip
      ..lineTo(0, -needleBaseWidth / 2) // Base top
      ..lineTo(0, needleBaseWidth / 2) // Base bottom
      ..close();

    canvas.drawPath(path, needlePaint);
    
    // Draw outer needle base
    canvas.drawCircle(Offset.zero, needleBaseWidth * 0.7, needlePaint);

    // Draw inner hole for needle base for visual depth
    final holePaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset.zero, needleBaseWidth * 0.35, holePaint);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GaugePainter oldDelegate) {
    return oldDelegate.value != value ||
        oldDelegate.minColor != minColor ||
        oldDelegate.midColor != midColor ||
        oldDelegate.maxColor != maxColor ||
        oldDelegate.needleColor != needleColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/*
EXAMPLE USAGE:

GaugeIndicator(
  value: 0.85,
  label: "Bullish",
  minLabel: "Strong Sell",
  maxLabel: "Strong Buy",
  size: 200, // Width of the gauge
)
*/
