import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stock_provider.dart';
import '../services/api_service.dart';
import '../core/theme/app_theme.dart';
import '../widgets/markets/fear_greed_meter.dart';

class MarketsScreen extends StatefulWidget {
  final String userRiskLabel;
  final int userRiskScore;

  const MarketsScreen({
    super.key,
    required this.userRiskLabel,
    required this.userRiskScore,
  });

  @override
  State<MarketsScreen> createState() => _MarketsScreenState();
}

class _MarketsScreenState extends State<MarketsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _selectedFundFilter = "All";
  
  bool _isLoadingOverview = true;
  Map<String, dynamic>? _overviewData;

  bool _isLoadingCalendar = true;
  Map<String, dynamic>? _calendarData;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchOverview();
    _fetchCalendar();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchOverview() async {
    final api = ApiService();
    final res = await api.getMarketOverview();
    if (mounted) {
      setState(() {
        _isLoadingOverview = false;
        if (res['success']) {
          _overviewData = res['data'];
        }
      });
    }
  }

  Future<void> _fetchCalendar() async {
    final api = ApiService();
    final res = await api.getMarketCalendar();
    if (mounted) {
      setState(() {
        _isLoadingCalendar = false;
        if (res['success']) {
          _calendarData = res['data'];
        }
      });
    }
  }

  // ---- TAB 1: Market Overview ----
  Widget _buildOverviewTab(ThemeData theme) {
    if (_isLoadingOverview) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1A3C34)));
    }

    final score = _overviewData?['sentimentScore'] ?? 55;
    final lastUpdatedRaw = _overviewData?['fetched_at_utc'] ?? _overviewData?['last_updated'] as String?;
    final sectors = _overviewData?['sectors'] as List<dynamic>? ?? [];
    
    String formattedTime = "Recently";
    if (lastUpdatedRaw != null) {
      try {
        final dt = DateTime.parse(lastUpdatedRaw).toLocal();
        final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
        final ampm = dt.hour >= 12 ? "PM" : "AM";
        final min = dt.minute.toString().padLeft(2, '0');
        formattedTime = "${dt.day}/${dt.month}/${dt.year} at $hour:$min $ampm";
      } catch (e) {}
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sync, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text("Last updated: $formattedTime", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 16),
        Center(child: FearGreedMeter(score: score.toDouble())),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFC9A84C).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFC9A84C).withValues(alpha: 0.3)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Sentiment is computed dynamically: Base score of 50 adjusted by India VIX deviation, plus NIFTY 50 momentum weighting.",
                style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1A3C34), fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                score <= 45 ? "The market is leaning towards FEAR based on high volatility (India VIX). Historically, disciplined buying during fear can yield higher returns." :
                score > 55 ? "The market is leaning towards GREED due to optimistic NIFTY momentum. Proceed with caution as corrections can happen." :
                "The market sentiment is currently NEUTRAL. Volatility and momentum are balanced. A great time for steady SIPs.",
                style: const TextStyle(color: Color(0xFF1A3C34), fontSize: 14, height: 1.4),
              ),
              const SizedBox(height: 12),
              Text(
                "Data sourced from Yahoo Finance.",
                style: TextStyle(color: const Color(0xFF1A3C34).withValues(alpha: 0.7), fontSize: 11, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
        Text("Sector Heatmap", style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF1A3C34))),
        const SizedBox(height: 16),
        _buildSectorHeatmap(sectors),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildIndexCard(String name, String price, String change, bool isPositive) {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(name.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF757575))),
          const SizedBox(height: 8),
          Text(price, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1A3C34))),
          const SizedBox(height: 4),
          Text(
            change, 
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isPositive ? const Color(0xFF4CAF50) : const Color(0xFFEF5350), 
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectorHeatmap(List<dynamic> sectors) {
    if (sectors.isEmpty) return const SizedBox();
    
    // Group into rows of 3
    List<Widget> rows = [];
    for (int i = 0; i < sectors.length; i += 3) {
      List<Widget> rowChildren = [];
      for (int j = 0; j < 3; j++) {
        if (i + j < sectors.length) {
          final s = sectors[i + j];
          final color = (s['isPositive'] == null) 
              ? Colors.grey 
              : ((s['isPositive'] == true) ? const Color(0xFF4CAF50) : const Color(0xFFEF5350));
          rowChildren.add(Expanded(child: _buildSectorBox(s['name'] ?? '', s['change'] ?? '', color, trackedAs: s['tracked_as'])));
        } else {
          rowChildren.add(Expanded(child: Container()));
        }
        if (j < 2) rowChildren.add(const SizedBox(width: 8));
      }
      rows.add(Row(children: rowChildren));
      if (i + 3 < sectors.length) rows.add(const SizedBox(height: 8));
    }
    
    return Column(children: rows);
  }

  Widget _buildSectorBox(String name, String change, Color color, {String? trackedAs}) {
    return Container(
      height: 90,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color == Colors.grey ? const Color(0xFF555555) : color.withValues(alpha: 1.0))),
              if (trackedAs != null && trackedAs.isNotEmpty && trackedAs != name)
                Text(trackedAs, style: const TextStyle(fontSize: 8, color: Colors.grey, fontStyle: FontStyle.italic), maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
          Text(change, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color == Colors.grey ? const Color(0xFF555555) : color.withValues(alpha: 1.0))),
        ],
      ),
    );
  }

  // ---- TAB 2: Mutual Funds ----
  Widget _buildMutualFundsTab(ThemeData theme) {
    final filters = ["All", "Equity", "Debt", "Hybrid", "ELSS"];
    return Consumer<StockProvider>(
      builder: (context, provider, child) {
        final filteredFunds = _selectedFundFilter == "All" 
            ? provider.funds 
            : provider.funds.where((f) => f.category == _selectedFundFilter).toList();
        final lastUpdatedRaw = provider.fundsFetchedAtUtc;
        String formattedTime = "Recently";
        if (lastUpdatedRaw != null) {
          try {
            final dt = DateTime.parse(lastUpdatedRaw).toLocal();
            final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
            final ampm = dt.hour >= 12 ? "PM" : "AM";
            final min = dt.minute.toString().padLeft(2, '0');
            formattedTime = "${dt.day}/${dt.month}/${dt.year} at $hour:$min $ampm";
          } catch (e) {}
        }
            
        return ListView(
          padding: const EdgeInsets.symmetric(vertical: 24),
          children: [
            if (provider.isLoadingFunds)
              const Padding(
                padding: EdgeInsets.only(bottom: 16),
                child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF1A3C34)))),
              )
            else if (provider.fundsFetchedAtUtc != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.sync, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text("Last updated: $formattedTime", style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: filters.map((f) => _buildTopicChip(
                  theme, 
                  f, 
                  isOutline: true,
                  isSelected: f == _selectedFundFilter,
                  onTap: () {
                    setState(() {
                      _selectedFundFilter = f;
                    });
                  }
                )).toList(),
              ),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  if (filteredFunds.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text("No funds found in this category", style: theme.textTheme.bodyMedium?.copyWith(color: const Color(0xFF555555))),
                      ),
                    ),
                  ...filteredFunds.map((fund) => Column(
                    children: [
                      _buildFundCard(theme, fund.name, fund.matchedSchemeName, fund.stars, fund.aum, "${fund.r1y.toStringAsFixed(1)}%", "${fund.r3y.toStringAsFixed(1)}%", "${fund.r5y.toStringAsFixed(1)}%"),
                      const SizedBox(height: 16),
                    ],
                  )),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ],
        );
      }
    );
  }

  Widget _buildTopicChip(ThemeData theme, String label, {bool isOutline = false, bool isSelected = false, VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFC9A84C) : (isOutline ? Colors.transparent : const Color(0xFF1A1A1A)),
          border: (isOutline && !isSelected) ? Border.all(color: const Color(0xFF222222)) : null,
          borderRadius: BorderRadius.circular(100),
        ),
        alignment: Alignment.center,
        child: Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: isSelected ? Colors.black : (isOutline ? const Color(0xFF555555) : Colors.white),
          ),
        ),
      ),
    );
  }

  Widget _buildFundCard(ThemeData theme, String name, String matchedSchemeName, int stars, String aum, String r1y, String r3y, String r5y) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF1A3C34)), maxLines: 2),
          if (matchedSchemeName.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text("Tracked as: $matchedSchemeName", style: const TextStyle(fontSize: 10, color: Color(0xFFC9A84C), fontStyle: FontStyle.italic)),
          ],
          const SizedBox(height: 8),
          Text("AUM $aum", style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF555555))),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFE8E5DE)),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildReturnColumn(theme, "1Y", r1y),
              _buildReturnColumn(theme, "3Y", r3y),
              _buildReturnColumn(theme, "5Y", r5y),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReturnColumn(ThemeData theme, String label, String ret) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(label, style: theme.textTheme.bodySmall?.copyWith(color: const Color(0xFF555555))),
        const SizedBox(height: 4),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(ret, key: ValueKey(ret), style: theme.textTheme.labelSmall?.copyWith(color: const Color(0xFF4CAF50))),
        ),
      ],
    );
  }

  // ---- TAB 3: Opportunity Calendar ----
  Widget _buildCalendarTab(ThemeData theme) {
    if (_isLoadingCalendar) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF1A3C34)));
    }

    final data = _calendarData ?? {};
    final staticEvents = data['static_events'] as List<dynamic>? ?? [];
    final liveEvents = data['live_events'] as List<dynamic>? ?? [];
    
    final fetchedAtRaw = data['fetched_at_utc'] as String?;
    String formattedTime = "Recently";
    if (fetchedAtRaw != null) {
      try {
        final dt = DateTime.parse(fetchedAtRaw).toLocal();
        final hour = dt.hour == 0 ? 12 : (dt.hour > 12 ? dt.hour - 12 : dt.hour);
        final ampm = dt.hour >= 12 ? "PM" : "AM";
        final min = dt.minute.toString().padLeft(2, '0');
        formattedTime = "${dt.day}/${dt.month}/${dt.year} at $hour:$min $ampm";
      } catch (e) {}
    }

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.sync, size: 14, color: Colors.grey),
            const SizedBox(width: 4),
            Text("Last updated: $formattedTime", style: const TextStyle(color: Colors.grey, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 32),
        Text("Live Events", style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF1A3C34))),
        const SizedBox(height: 16),
        if (liveEvents.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
            ),
            child: const Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey, size: 20),
                SizedBox(width: 12),
                Expanded(child: Text("No live IPOs detected at this time.", style: TextStyle(color: Colors.grey, fontSize: 13))),
              ],
            ),
          )
        else
          ...liveEvents.map((e) => _buildCalendarEvent(e['title'], e['date'], e['description'], Icons.business, const Color(0xFFC9A84C))),
          
        const SizedBox(height: 32),
        Text("Static Events", style: theme.textTheme.titleMedium?.copyWith(color: const Color(0xFF1A3C34))),
        const SizedBox(height: 4),
        const Text("Manually verified events. RBI/Tax dates are fixed.", style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic)),
        const SizedBox(height: 16),
        ...staticEvents.map((e) {
            IconData icon = Icons.event;
            Color color = const Color(0xFF555555);
            if (e['type'] == 'Economy') { icon = Icons.account_balance; color = const Color(0xFF1A3C34); }
            if (e['type'] == 'TAX') { icon = Icons.receipt_long; color = const Color(0xFFEF5350); }
            return _buildCalendarEvent(e['title'], e['date'], e['description'], icon, color);
        }),
        const SizedBox(height: 80),
      ],
    );
  }

  Widget _buildCalendarEvent(String title, String date, String description, IconData icon, Color iconColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE8E5DE), width: 0.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ]
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1A3C34))),
                const SizedBox(height: 4),
                Text(date, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFFC9A84C))),
                const SizedBox(height: 8),
                Text(description, style: const TextStyle(color: Color(0xFF757575), fontSize: 13, height: 1.4)),
              ],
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
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F7F4),
        elevation: 0,
        title: Text("Markets", style: theme.textTheme.titleLarge?.copyWith(color: const Color(0xFF1A3C34))),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          labelColor: const Color(0xFF1A3C34),
          unselectedLabelColor: const Color(0xFF555555),
          indicator: const UnderlineTabIndicator(
            borderSide: BorderSide(width: 1.5, color: Color(0xFF1A3C34)),
            insets: EdgeInsets.symmetric(horizontal: 16.0),
          ),
          tabs: const [
            Tab(text: "Market Overview"),
            Tab(text: "Mutual Funds"),
            Tab(text: "Opportunity Calendar"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(theme),
          _buildMutualFundsTab(theme),
          _buildCalendarTab(theme),
        ],
      ),
    );
  }
}
