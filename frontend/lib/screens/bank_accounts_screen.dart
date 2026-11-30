import 'dart:math' as math;
import 'package:flutter/material.dart';
class BankAccountsScreen extends StatefulWidget {
  final String userName;

  const BankAccountsScreen({
    super.key,
    required this.userName,
  });

  @override
  State<BankAccountsScreen> createState() => _BankAccountsScreenState();
}

class _BankAccountsScreenState extends State<BankAccountsScreen> {
  // Cashflow Segment State: 0 = Inflow, 1 = Outflow, 2 = Netflow
  int _selectedCashflowSegment = 0; 

  // Mock data for 6 months (TODO: wire to GET /bank/cashflow API)
  final List<String> _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
  final List<double> _inflowData = [120000, 115000, 130000, 125000, 140000, 120000];
  final List<double> _outflowData = [80000, 85000, 75000, 90000, 85000, 95000];
  
  List<double> get _currentChartData {
    if (_selectedCashflowSegment == 0) return _inflowData;
    if (_selectedCashflowSegment == 1) return _outflowData;
    // Netflow
    return List.generate(6, (i) => _inflowData[i] - _outflowData[i]);
  }

  Color get _currentChartColor {
    if (_selectedCashflowSegment == 0) return const Color(0xFF00C896); // Mint
    if (_selectedCashflowSegment == 1) return Colors.redAccent.shade200; // Coral
    return Colors.purpleAccent; // Purple
  }

  String _formatIndianCurrency(double amount) {
    String numStr = amount.toInt().abs().toString();
    if (numStr.length <= 3) return '${amount < 0 ? '-' : ''}₹$numStr';

    String lastThree = numStr.substring(numStr.length - 3);
    String otherNumbers = numStr.substring(0, numStr.length - 3);

    String result = "";
    int count = 0;
    for (int i = otherNumbers.length - 1; i >= 0; i--) {
      result = otherNumbers[i] + result;
      count++;
      if (count % 2 == 0 && i != 0) {
        result = ',$result';
      }
    }
    String prefix = amount < 0 ? '-₹' : '₹';
    return '$prefix$result,$lastThree';
  }

  Widget _buildAccountChip(ThemeData theme, String bank, String account, double balance) {
    return Container(
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      width: 160,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_balance, color: Colors.white70, size: 16),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  bank,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            account,
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
          ),
          const Spacer(),
          Text(
            _formatIndianCurrency(balance),
            style: theme.textTheme.titleMedium?.copyWith(
              color: const Color(0xFF00C896), // Mint green requested for balances
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkAccountChip(ThemeData theme) {
    return InkWell(
      onTap: () {
        // TODO: trigger Setu/Finvu AA SDK
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(right: 16),
        width: 160,
        decoration: BoxDecoration(
          color: theme.colorScheme.surface.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(16),
          // Fallback to solid border to prevent heavy dotted_border dependencies
          border: Border.all(color: Colors.white30, width: 1.5), 
        ),
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_circle_outline, color: Colors.white70, size: 28),
              SizedBox(height: 8),
              Text(
                "Link Account",
                style: TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFootprintChip(ThemeData theme, IconData icon, Color iconColor, String label, double amount) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: iconColor, size: 20),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                  fontSize: 10,
                ),
              ),
              Text(
                _formatIndianCurrency(amount),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedControl(ThemeData theme) {
    final List<String> segments = ["Inflow", "Outflow", "Netflow"];
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: List.generate(segments.length, (index) {
          bool isSelected = _selectedCashflowSegment == index;
          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() => _selectedCashflowSegment = index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  // Dynamic color based on the selected segment type
                  color: isSelected ? _currentChartColor.withValues(alpha: 0.15) : Colors.transparent,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  segments[index],
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: isSelected ? _currentChartColor : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildIdleCashCallout(ThemeData theme) {
    return InkWell(
      onTap: () {
        // TODO: wire to GET /bank/idle-cash API redirect
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.purpleAccent.withValues(alpha: 0.5), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.purpleAccent.withValues(alpha: 0.1),
              blurRadius: 16,
              spreadRadius: 4,
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "You have ₹45,000 in idle cash",
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Put it to work — explore investment options",
                    style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Icon(Icons.arrow_forward_ios, color: Colors.purpleAccent, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorizationNudge(ThemeData theme) {
    return InkWell(
      onTap: () {
        // TODO: navigate to transaction categorization screen
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        alignment: Alignment.center,
        child: Text(
          "12 transactions left — Categorise now >",
          style: theme.textTheme.titleMedium?.copyWith(
            color: Colors.orangeAccent,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Scaffold completely isolated with Dark Theme override
    final baseTheme = Theme.of(context);
    final darkTheme = ThemeData.dark().copyWith(
      colorScheme: ColorScheme.dark(
        primary: baseTheme.colorScheme.primary,
        secondary: baseTheme.colorScheme.secondary,
        surface: const Color(0xFF1C1C1E),
      ),
      scaffoldBackgroundColor: const Color(0xFF0A0A0A),
    );

    return Theme(
      data: darkTheme,
      child: Scaffold(
        backgroundColor: darkTheme.scaffoldBackgroundColor,
        appBar: AppBar(
          backgroundColor: darkTheme.scaffoldBackgroundColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // SECTION 1: HEADER
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Bank Accounts",
                      style: darkTheme.textTheme.headlineMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _formatIndianCurrency(264320),
                      style: darkTheme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Total across all accounts",
                      style: darkTheme.textTheme.bodyMedium?.copyWith(color: Colors.white54),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SECTION 2: LINKED ACCOUNTS
              SizedBox(
                height: 120,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildAccountChip(darkTheme, "HDFC Bank", "HDFC ••••8912", 184500),
                    _buildAccountChip(darkTheme, "SBI", "SBI ••••4521", 79820),
                    _buildLinkAccountChip(darkTheme),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SECTION 3: FINANCIAL FOOTPRINT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Text(
                  "Your financial footprint",
                  style: darkTheme.textTheme.titleMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 60,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    _buildFootprintChip(darkTheme, Icons.shopping_bag, Colors.pinkAccent, "Shopping", 12400),
                    _buildFootprintChip(darkTheme, Icons.restaurant, Colors.orangeAccent, "Food", 8200),
                    _buildFootprintChip(darkTheme, Icons.local_grocery_store, Colors.greenAccent, "Grocery", 6500),
                    _buildFootprintChip(darkTheme, Icons.payment, Colors.blueAccent, "EMI", 15000),
                    _buildFootprintChip(darkTheme, Icons.flight, Colors.tealAccent, "Travel", 22000),
                    _buildFootprintChip(darkTheme, Icons.movie, Colors.purpleAccent, "Entertainment", 4000),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SECTION 4: CASHFLOW CHART
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  children: [
                    _buildSegmentedControl(darkTheme),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 180,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _BarChartPainter(_currentChartData, _currentChartColor),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Month Labels tightly aligned beneath bars
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _months.map((m) => SizedBox(
                        width: 24, // Same width exactly as barWidth
                        child: Center(
                          child: Text(
                            m,
                            style: darkTheme.textTheme.bodySmall?.copyWith(
                              color: Colors.white54, 
                              fontSize: 10,
                            ),
                          ),
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // SECTION 5: IDLE CASH CALLOUT
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildIdleCashCallout(darkTheme),
              ),

              const SizedBox(height: 24),

              // SECTION 6: CATEGORIZATION NUDGE
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: _buildCategorizationNudge(darkTheme),
              ),
              
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }
}

// Chart drawing logic natively handling 0-baselines and negatives
class _BarChartPainter extends CustomPainter {
  final List<double> data;
  final Color barColor;

  _BarChartPainter(this.data, this.barColor);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final paint = Paint()
      ..color = barColor
      ..style = PaintingStyle.fill;

    final maxValRaw = data.reduce((a, b) => a > b ? a : b);
    final minValRaw = data.reduce((a, b) => a < b ? a : b);
    final maxAbs = math.max(maxValRaw.abs(), minValRaw.abs());
    
    // Automatically anchors to center if netflow hits negatives
    final bool hasNegative = minValRaw < 0;
    final double zeroY = hasNegative ? size.height / 2 : size.height;
    final double pixelPerUnit = maxAbs == 0 ? 0 : (hasNegative ? (size.height / 2) / maxAbs : size.height / maxAbs);

    final double barWidth = 24.0;
    final double spacing = (size.width - (data.length * barWidth)) / (data.length - 1);

    for (int i = 0; i < data.length; i++) {
      final double val = data[i];
      final double barHeight = val.abs() * pixelPerUnit;
      
      final double x = i * (barWidth + spacing);
      final double y = val >= 0 ? zeroY - barHeight : zeroY;

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, barWidth, barHeight),
          const Radius.circular(4),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.barColor != barColor;
  }
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const BankAccountsScreen(
      userName: "Ramesh",
    ),
  ),
);
*/
