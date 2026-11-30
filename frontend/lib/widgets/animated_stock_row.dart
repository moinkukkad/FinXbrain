import 'package:flutter/material.dart';
import '../providers/stock_provider.dart';

class AnimatedStockRow extends StatelessWidget {
  final StockModel stock;
  final VoidCallback? onTap;

  const AnimatedStockRow({
    super.key,
    required this.stock,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String formattedPrice = "₹${stock.price.toStringAsFixed(2)}";
    final String formattedChange = "${stock.isPositive ? '+' : ''}${stock.changePercent.toStringAsFixed(2)}%";

    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        stock.symbol.toUpperCase(), 
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          color: stock.isPositive ? const Color(0xFF4CAF50) : const Color(0xFFEF5350), 
                          fontSize: 13
                        )
                      ),
                      if (stock.isVerified)
                        const Padding(
                          padding: EdgeInsets.only(left: 4.0),
                          child: Tooltip(
                            message: 'Verified by consensus',
                            child: Icon(Icons.security, size: 12, color: Color(0xFFC9A84C)),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    stock.companyName, 
                    style: const TextStyle(color: Color(0xFF555555), fontSize: 11),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            
            // Mini Sparkline placeholder (Groww style)
            Container(
              width: 60,
              height: 24,
              margin: const EdgeInsets.symmetric(horizontal: 16),
              // We simulate a line chart by drawing a simple curved line or just a placeholder box for now.
              child: CustomPaint(
                painter: _SparklinePainter(isPositive: stock.isPositive),
              ),
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return FadeTransition(opacity: animation, child: child);
                  },
                  child: Text(
                    formattedPrice, 
                    key: ValueKey<String>(formattedPrice),
                    style: const TextStyle(color: Colors.black, fontSize: 13, fontWeight: FontWeight.bold)
                  ),
                ),
                const SizedBox(height: 4),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: Text(
                    formattedChange, 
                    key: ValueKey<String>(formattedChange),
                    style: TextStyle(
                      color: stock.isPositive ? const Color(0xFF4CAF50) : const Color(0xFFEF5350),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SparklinePainter extends CustomPainter {
  final bool isPositive;
  _SparklinePainter({required this.isPositive});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = isPositive ? const Color(0xFF4CAF50) : const Color(0xFFEF5350)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
      
    final path = Path();
    path.moveTo(0, size.height * 0.8);
    // Draw a generic squiggly line pointing up or down
    if (isPositive) {
      path.quadraticBezierTo(size.width * 0.25, size.height * 0.2, size.width * 0.5, size.height * 0.5);
      path.quadraticBezierTo(size.width * 0.75, size.height * 0.8, size.width, size.height * 0.1);
    } else {
      path.quadraticBezierTo(size.width * 0.25, size.height * 0.8, size.width * 0.5, size.height * 0.5);
      path.quadraticBezierTo(size.width * 0.75, size.height * 0.2, size.width, size.height * 0.9);
    }
    
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
