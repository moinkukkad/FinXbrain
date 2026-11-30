import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:financial_advisory_app/widgets/index.dart'; // Standard widget import

class StockDetailScreen extends StatefulWidget {
  final String symbol;
  final String companyName;
  final double currentPrice;
  final double changeAmount;
  final double changePct;
  final String userRiskLabel;

  const StockDetailScreen({
    super.key,
    required this.symbol,
    required this.companyName,
    required this.currentPrice,
    required this.changeAmount,
    required this.changePct,
    required this.userRiskLabel,
  });

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    // 4 Tabs: Overview, Forecast, Fundamentals, News
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildTopHeader(ThemeData theme) {
    final bool isPositive = widget.changeAmount >= 0;
    // Semantic colors mapping explicitly requested for positive/negative change
    final Color changeColor = isPositive ? Colors.greenAccent : Colors.redAccent;
    final String sign = isPositive ? "+" : "";

    // Mock sparkline wave data (30 points)
    final List<double> sparkData = List.generate(
      30, 
      (i) => 100 + math.sin(i * 0.4) * 20 + (i * 0.5)
    );

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1A3C34),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Custom Top App Bar Row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.symbol,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: Colors.white, 
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          widget.companyName,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.white70,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.bookmark_border, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
            ),
            
            // Price & Change Data
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "₹${widget.currentPrice.toStringAsFixed(2)}",
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "$sign₹${widget.changeAmount.toStringAsFixed(2)} ($sign${widget.changePct.toStringAsFixed(2)}%)",
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: changeColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 16),

            // Sparkline Graph Overlay
            SizedBox(
              height: 60,
              width: double.infinity,
              child: CustomPaint(painter: _SparklinePainter(sparkData)),
            ),
            
            const SizedBox(height: 16),
            
            // OHLC Readout
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildOhlcItem(theme, "Open", widget.currentPrice - 20),
                  _buildOhlcItem(theme, "High", widget.currentPrice + 50),
                  _buildOhlcItem(theme, "Low", widget.currentPrice - 40),
                  _buildOhlcItem(theme, "Close", widget.currentPrice),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildOhlcItem(ThemeData theme, String label, double value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label, 
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.white54, 
            fontSize: 10,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value.toStringAsFixed(1),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white, 
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildTabBar(ThemeData theme) {
    return Container(
      color: const Color(0xFFF8F7F4),
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        labelColor: const Color(0xFF1A3C34),
        unselectedLabelColor: const Color(0xFF888888),
        indicatorColor: const Color(0xFF1A3C34),
        indicatorWeight: 3,
        tabs: const [
          Tab(text: "Overview"),
          Tab(text: "Forecast"),
          Tab(text: "Fundamentals"),
          Tab(text: "News"),
        ],
      ),
    );
  }

  Widget _buildMetricCard(ThemeData theme, String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label, 
          style: theme.textTheme.bodySmall?.copyWith(
            color: const Color(0xFF555555),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value, 
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1A3C34),
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(ThemeData theme, Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8, 
          height: 8, 
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label, 
          style: theme.textTheme.bodySmall?.copyWith(fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildOverviewTab(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Key Metrics", 
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // 2x3 Metrics Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 2.5,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              _buildMetricCard(theme, "Market Cap", "₹2.4T"),
              _buildMetricCard(theme, "P/E Ratio", "34.2"),
              _buildMetricCard(theme, "EPS (TTM)", "₹82.50"),
              _buildMetricCard(theme, "52W High", "₹2,950.0"),
              _buildMetricCard(theme, "52W Low", "₹1,840.0"),
              _buildMetricCard(theme, "Volume", "12.4M"),
            ],
          ),
          
          const SizedBox(height: 40),
          
          Text(
            "Technical Trends", 
            style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(
                      height: 120, 
                      child: GaugeIndicator(value: 0.8, label: "Bullish", minLabel: "Strong Sell", maxLabel: "Strong Buy", size: 120),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: Colors.green.shade600.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(100)),
                      child: Text("Short Term", style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold, fontSize: 10)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    const SizedBox(
                      height: 120,
                      child: GaugeIndicator(value: 0.6, label: "Neutral", minLabel: "Strong Sell", maxLabel: "Strong Buy", size: 120),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: Colors.orange.shade600.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(100)),
                      child: Text("Long Term", style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.bold, fontSize: 10)),
                    ),
                  ],
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 24),
          
          // Insight Banner (Inverting surface colors for dark background effect)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.insights, color: theme.colorScheme.surface, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    "Momentum is strong. Stock trading above 50-day moving average.",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.surface,
                      fontWeight: FontWeight.w500,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 48),
          
          Text("Analyst Ratings", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          
          Center(
            child: Container(
              width: 80, 
              height: 80,
              decoration: BoxDecoration(
                color: Colors.green.shade600,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: const Text(
                "STRONG\nBUY",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          ),
          
          const SizedBox(height: 32),
          
          // Stacked Segment Bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: Row(
              children: [
                Expanded(flex: 50, child: Container(height: 8, color: Colors.green.shade700)),
                Expanded(flex: 30, child: Container(height: 8, color: Colors.green.shade400)),
                Expanded(flex: 15, child: Container(height: 8, color: Colors.orange.shade400)),
                Expanded(flex: 5, child: Container(height: 8, color: Colors.red.shade400)),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Legend
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              _buildLegendItem(theme, Colors.green.shade700, "Strong Buy (50%)"),
              _buildLegendItem(theme, Colors.green.shade400, "Buy (30%)"),
              _buildLegendItem(theme, Colors.orange.shade400, "Hold (15%)"),
              _buildLegendItem(theme, Colors.red.shade400, "Sell (5%)"),
            ],
          ),
          
          const SizedBox(height: 48), // Padding before scroll end
        ],
      ),
    );
  }

  Widget _buildForecastTab(ThemeData theme) {
    return Center(
      child: Text(
        "Forecast data coming soon",
        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
    );
  }

  Widget _buildFundamentalsTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24),
      children: [
        _buildFundRow(theme, "Revenue (TTM)", "₹1.42L Cr", 0),
        _buildFundRow(theme, "Net Profit (TTM)", "₹14,500 Cr", 1),
        _buildFundRow(theme, "Debt / Equity", "0.85", 0),
        _buildFundRow(theme, "ROE", "18.4%", 1),
        _buildFundRow(theme, "ROCE", "21.2%", 0),
        _buildFundRow(theme, "Promoter Holding", "42.5%", 1),
      ],
    );
  }

  Widget _buildFundRow(ThemeData theme, String key, String value, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: index.isEven ? theme.colorScheme.onSurface.withValues(alpha: 0.03) : Colors.transparent,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(key, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          Text(value, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildNewsTab(ThemeData theme) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildNewsCard(theme, "Company announces Q3 blockbuster results, exceeding all estimates", "MoneyControl", "2h ago", "Earnings"),
        _buildNewsCard(theme, "New production facility opening to expand capacity by 20%", "Economic Times", "5h ago", "Expansion"),
        _buildNewsCard(theme, "CEO steps down after 10 years, names successor", "Bloomberg", "1d ago", "Leadership"),
      ],
    );
  }

  Widget _buildNewsCard(ThemeData theme, String headline, String source, String time, String tag) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "$source • $time", 
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tag, 
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary, 
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            headline,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold, 
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      body: Column(
        children: [
          _buildTopHeader(theme),
          _buildTabBar(theme),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildOverviewTab(theme),
                _buildForecastTab(theme),
                _buildFundamentalsTab(theme),
                _buildNewsTab(theme),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Sparkline graph drawing logic
class _SparklinePainter extends CustomPainter {
  final List<double> data;

  _SparklinePainter(this.data);

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final double maxVal = data.reduce(math.max);
    final double minVal = data.reduce(math.min);
    final double range = maxVal - minVal == 0 ? 1 : maxVal - minVal;

    final path = Path();
    final fillPath = Path();

    final double stepX = size.width / (data.length - 1);
    
    for (int i = 0; i < data.length; i++) {
      final double normalized = (data[i] - minVal) / range;
      final double x = i * stepX;
      // Provide a tiny vertical padding so the stroke doesn't clip on extremes
      final double y = size.height * 0.9 - (normalized * size.height * 0.8) + (size.height * 0.05);
      
      if (i == 0) {
        path.moveTo(x, y);
        fillPath.moveTo(x, size.height);
        fillPath.lineTo(x, y);
      } else {
        path.lineTo(x, y);
        fillPath.lineTo(x, y);
      }
    }
    
    fillPath.lineTo(size.width, size.height);
    fillPath.close();

    final paintLine = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final paintFill = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Colors.white.withValues(alpha: 0.3), Colors.white.withValues(alpha: 0.0)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..style = PaintingStyle.fill;

    canvas.drawPath(fillPath, paintFill);
    canvas.drawPath(path, paintLine);
  }

  @override
  bool shouldRepaint(covariant _SparklinePainter oldDelegate) => false;
}

/*
EXAMPLE USAGE:

Navigator.push(
  context,
  MaterialPageRoute(
    builder: (context) => const StockDetailScreen(
      symbol: "TATAMOTORS",
      companyName: "Tata Motors Ltd.",
      currentPrice: 984.50,
      changeAmount: 14.20,
      changePct: 1.46,
      userRiskLabel: "Moderate",
    ),
  ),
);
*/
