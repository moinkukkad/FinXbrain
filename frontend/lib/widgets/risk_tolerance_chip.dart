import 'dart:math' as math;
import 'package:flutter/material.dart';

class RiskToleranceChip extends StatelessWidget {
  final int score;
  final String label;
  final VoidCallback onTap;
  final bool isUnset;

  const RiskToleranceChip({
    super.key,
    required this.score,
    required this.label,
    required this.onTap,
    this.isUnset = false,
  });

  Color _getBadgeColor(BuildContext context) {
    final theme = Theme.of(context);
    final l = label.toLowerCase();
    if (l.contains('conservative')) return theme.colorScheme.primary; // Greenish in app theme
    if (l.contains('moderate')) return Colors.orange; // Standard orange for warning/moderate
    return theme.colorScheme.error; // Red
  }

  void _showBottomSheet(BuildContext context, Color badgeColor) {
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: theme.scaffoldBackgroundColor,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "Your Risk Profile",
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 32),
              
              // Semi-circle Gauge
              SizedBox(
                width: 200,
                height: 100,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    CustomPaint(
                      size: const Size(200, 100),
                      painter: SemiCircleGaugePainter(
                        score: score,
                        conservativeColor: theme.colorScheme.primary,
                        moderateColor: Colors.orange,
                        aggressiveColor: theme.colorScheme.error,
                        trackColor: theme.dividerColor.withValues(alpha: 0.3),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "$score",
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: badgeColor,
                              height: 1.0,
                            ),
                          ),
                          Text(
                            "/ 100",
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // 3-tier label indicator
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Action Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pop(ctx);
                    onTap();
                  },
                  child: const Text(
                    "Retake Risk Assessment",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final badgeColor = _getBadgeColor(context);

    if (isUnset) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(100),
        child: CustomPaint(
          painter: DashedBorderPainter(color: theme.colorScheme.outline),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add_circle_outline, size: 16, color: theme.colorScheme.outline),
                const SizedBox(width: 8),
                Text(
                  "Set Risk Profile",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: () => _showBottomSheet(context, badgeColor),
      borderRadius: BorderRadius.circular(100),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: badgeColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(100),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: badgeColor,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              "$score • $label",
              style: theme.textTheme.bodyMedium?.copyWith(
                color: badgeColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;

  DashedBorderPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(100));
    final path = Path()..addRRect(rrect);

    final dashWidth = 6.0;
    final dashSpace = 4.0;

    for (var metric in path.computeMetrics()) {
      double distance = 0.0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class SemiCircleGaugePainter extends CustomPainter {
  final int score;
  final Color conservativeColor;
  final Color moderateColor;
  final Color aggressiveColor;
  final Color trackColor;

  SemiCircleGaugePainter({
    required this.score,
    required this.conservativeColor,
    required this.moderateColor,
    required this.aggressiveColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = 16.0;
    
    // Bounding box for the arc must account for stroke width
    final rect = Rect.fromLTWH(
      strokeWidth / 2,
      strokeWidth / 2,
      size.width - strokeWidth,
      (size.height * 2) - strokeWidth,
    );

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    // Draw background track
    paint.color = trackColor;
    canvas.drawArc(rect, math.pi, math.pi, false, paint);

    // Determine active color
    Color activeColor;
    if (score <= 40) {
      activeColor = conservativeColor;
    } else if (score <= 70) {
      activeColor = moderateColor;
    } else {
      activeColor = aggressiveColor;
    }

    paint.color = activeColor;
    
    final clampedScore = score.clamp(0, 100);
    final sweepAngle = (clampedScore / 100) * math.pi;

    canvas.drawArc(rect, math.pi, sweepAngle, false, paint);
  }

  @override
  bool shouldRepaint(covariant SemiCircleGaugePainter oldDelegate) {
    return oldDelegate.score != score ||
        oldDelegate.conservativeColor != conservativeColor ||
        oldDelegate.moderateColor != moderateColor ||
        oldDelegate.aggressiveColor != aggressiveColor ||
        oldDelegate.trackColor != trackColor;
  }
}

/*
EXAMPLE USAGE:

// Case 1: Unset profile
RiskToleranceChip(
  score: 0,
  label: '',
  isUnset: true,
  onTap: () {
    // Navigate to risk assessment questionnaire
  },
)

// Case 2: Set profile (Conservative)
RiskToleranceChip(
  score: 35,
  label: 'Conservative',
  onTap: () {
    // Retake assessment logic
  },
)

// Case 3: Set profile (Moderate)
RiskToleranceChip(
  score: 65,
  label: 'Moderate',
  onTap: () {
    // Retake assessment logic
  },
)

// Case 4: Set profile (Aggressive)
RiskToleranceChip(
  score: 85,
  label: 'Aggressive',
  onTap: () {
    // Retake assessment logic
  },
)
*/
