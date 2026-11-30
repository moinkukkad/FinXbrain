import '../utils/formatters.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:math';
import 'package:fl_chart/fl_chart.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import '../core/theme/app_theme.dart';

class SipCalculatorScreen extends StatefulWidget {
  const SipCalculatorScreen({super.key});

  @override
  State<SipCalculatorScreen> createState() => _SipCalculatorScreenState();
}

class _SipCalculatorScreenState extends State<SipCalculatorScreen> with SingleTickerProviderStateMixin {
  final GlobalKey _globalKey = GlobalKey();
  late TabController _tabController;

  double _investmentAmount = 5000;
  double _expectedReturn = 12;
  double _timePeriod = 10;
  bool _adjustForInflation = false;
  final double _inflationRate = 6.0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _shareScreenshot() async {
    try {
      RenderRepaintBoundary boundary = _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final directory = (await getTemporaryDirectory()).path;
      var byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      var pngBytes = byteData!.buffer.asUint8List();
      File imgFile = File('$directory/sip_calculation.png');
      await imgFile.writeAsBytes(pngBytes);
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(imgFile.path)], text: 'My Financial Projection from FinAdvisor!');
    } catch (e) {
      debugPrint(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isSip = _tabController.index == 0;
    
    double actualReturn = _adjustForInflation ? max(1.0, _expectedReturn - _inflationRate) : _expectedReturn;

    double investedAmount = isSip ? _investmentAmount * 12 * _timePeriod : _investmentAmount;
    double expectedValue = 0;
    double wealthGained = 0;

    if (isSip) {
      double monthlyRate = actualReturn / 12 / 100;
      double months = _timePeriod * 12;
      expectedValue = _investmentAmount * ((pow(1 + monthlyRate, months) - 1) / monthlyRate) * (1 + monthlyRate);
    } else {
      expectedValue = _investmentAmount * pow(1 + (actualReturn / 100), _timePeriod);
    }
    wealthGained = expectedValue - investedAmount;

    List<FlSpot> investedSpots = [];
    List<FlSpot> totalSpots = [];

    for (int year = 1; year <= _timePeriod.toInt(); year++) {
      double curInvested = isSip ? _investmentAmount * 12 * year : _investmentAmount;
      double curTotal = 0;
      if (isSip) {
        double r = actualReturn / 12 / 100;
        double n = year * 12.0;
        curTotal = _investmentAmount * ((pow(1 + r, n) - 1) / r) * (1 + r);
      } else {
        curTotal = _investmentAmount * pow(1 + (actualReturn / 100), year);
      }
      investedSpots.add(FlSpot(year.toDouble(), curInvested));
      totalSpots.add(FlSpot(year.toDouble(), curTotal));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F7F4),
      appBar: AppBar(
        title: const Text('Investment Calculator', style: TextStyle(color: Color(0xFF1A3C34), fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFFF8F7F4),
        iconTheme: const IconThemeData(color: Color(0xFF1A3C34)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: () {
              showDialog(
                context: context,
                builder: (ctx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: AppTheme.radiusMedium),
                  title: const Text('SIP vs Lumpsum', style: TextStyle(fontWeight: FontWeight.bold)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('• SIP (Systematic Investment Plan): Investing a small fixed amount every month. Great for beginners, builds a habit, and reduces market timing risks through Rupee Cost Averaging.', style: TextStyle(height: 1.5, fontSize: 14)),
                      SizedBox(height: 12),
                      Text('• Lumpsum: Investing a large amount all at once. Good when you receive a bonus or windfall.', style: TextStyle(height: 1.5, fontSize: 14)),
                      SizedBox(height: 12),
                      Text('• Compounding: Earning returns on your returns. The longer you invest, the faster your money grows magically!', style: TextStyle(height: 1.5, fontSize: 14)),
                    ],
                  ),
                  actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('GOT IT'))],
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: _shareScreenshot,
          )
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF1A3C34),
          unselectedLabelColor: const Color(0xFF888888),
          indicatorColor: const Color(0xFF1A3C34),
          tabs: const [
            Tab(text: 'SIP'),
            Tab(text: 'LUMPSUM'),
          ],
        ),
      ),
      body: RepaintBoundary(
        key: _globalKey,
        child: Container(
          color: const Color(0xFFF8F7F4),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _buildSlider('Investment Amount', '₹', 500, 100000, _investmentAmount, (val) {
                HapticFeedback.selectionClick();
                setState(() => _investmentAmount = val);
              }, isSip ? 'Monthly Investment' : 'Total Investment'),
              _buildSlider('Expected Return Rate', '%', 1, 30, _expectedReturn, (val) {
                HapticFeedback.selectionClick();
                setState(() => _expectedReturn = val);
              }),
              _buildSlider('Time Period', 'Yr', 1, 40, _timePeriod, (val) {
                HapticFeedback.selectionClick();
                setState(() => _timePeriod = val);
              }),
              
              SwitchListTile(
                title: const Text('Inflation Adjusted (6%)', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Shows real purchasing power of returns', style: TextStyle(fontSize: 12)),
                value: _adjustForInflation,
                onChanged: (val) {
                  setState(() => _adjustForInflation = val);
                },
                contentPadding: EdgeInsets.zero,
              ),

              const SizedBox(height: 16),
              Container(
                decoration: const BoxDecoration(
                  color: Colors.transparent,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      _buildResultRow('Invested Amount', investedAmount),
                      const SizedBox(height: 8),
                      _buildResultRow('Est. Returns', wealthGained, color: const Color(0xFF4CAF50)),
                      const Divider(height: 24, color: Color(0xFFE8E5DE)),
                      _buildResultRow('Total Value', expectedValue, isTotal: true),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: AppTheme.radiusMedium,
                  border: Border.all(color: Theme.of(context).primaryColor.withValues(alpha: 0.5))
                ),
                child: Row(
                  children: [
                    const Icon(Icons.lightbulb, color: AppTheme.warning, size: 32),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Without Investing', style: TextStyle(color: Color(0xFF757575), fontSize: 12)),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: investedAmount),
                            duration: const Duration(milliseconds: 500),
                            builder: (context, val, _) => Text(AppFormatters.formatDynamic(val, Localizations.localeOf(context).toString()), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                          ),
                          const SizedBox(height: 8),
                          Text('With ${isSip ? 'SIP' : 'Lumpsum'}', style: TextStyle(color: Theme.of(context).primaryColor, fontSize: 12, fontWeight: FontWeight.bold)),
                          TweenAnimationBuilder<double>(
                            tween: Tween(begin: 0, end: expectedValue),
                            duration: const Duration(milliseconds: 500),
                            builder: (context, val, _) => Text(AppFormatters.formatDynamic(val, Localizations.localeOf(context).toString()), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Theme.of(context).primaryColor)),
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              const SizedBox(height: 24),
              const Text('Wealth Growth Projection', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.0, end: 1.0),
                duration: const Duration(milliseconds: 1500),
                curve: Curves.easeOutCubic,
                builder: (context, animationVal, child) {
                  return SizedBox(
                    height: 250,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              getTitlesWidget: (value, meta) => Text('${value.toInt()}y', style: const TextStyle(fontSize: 10, color: Color(0xFF757575))),
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: totalSpots.map((s) => FlSpot(s.x, s.y * animationVal)).toList(),
                            isCurved: true,
                            color: Theme.of(context).primaryColor,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Theme.of(context).primaryColor.withValues(alpha: 0.3 * animationVal),
                            ),
                          ),
                          LineChartBarData(
                            spots: investedSpots.map((s) => FlSpot(s.x, s.y * animationVal)).toList(),
                            isCurved: true,
                            color: Color(0xFF757575),
                            barWidth: 2,
                            isStrokeCapRound: true,
                            dotData: FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.grey.withValues(alpha: 0.3 * animationVal),
                            ),
                          ),
                        ],
                      ),
                      duration: const Duration(milliseconds: 150),
                    ),
                  );
                }
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(width: 12, height: 12, color: Color(0xFF757575)), const SizedBox(width: 4), const Text('Invested'),
                  const SizedBox(width: 16),
                  Container(width: 12, height: 12, color: Theme.of(context).primaryColor), const SizedBox(width: 4), const Text('Total Value'),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSlider(String label, String unit, double min, double max, double value, Function(double) onChanged, [String? overrideLabel]) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(overrideLabel ?? label, style: const TextStyle(fontWeight: FontWeight.bold)),
            InkWell(
              onTap: () {
                TextEditingController controller = TextEditingController(text: value.toInt().toString());
                showDialog(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    title: Text('Enter $label'),
                    content: TextField(
                      controller: controller,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(suffixText: unit),
                      autofocus: true,
                    ),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('CANCEL')),
                      TextButton(
                        onPressed: () {
                          double? newVal = double.tryParse(controller.text);
                          if (newVal != null && newVal >= min && newVal <= max) {
                            onChanged(newVal);
                          }
                          Navigator.pop(ctx);
                        },
                        child: const Text('OK'),
                      ),
                    ],
                  ),
                );
              },
              borderRadius: AppTheme.radiusSmall,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Theme.of(context).primaryColor.withValues(alpha: 0.1), borderRadius: AppTheme.radiusSmall),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: value, end: value),
                      duration: const Duration(milliseconds: 100),
                      builder: (context, val, _) {
                        return Text(unit == '₹' ? AppFormatters.formatDynamic(val, Localizations.localeOf(context).toString()) : '${val.toInt()}$unit', style: TextStyle(color: Theme.of(context).primaryColor, fontWeight: FontWeight.bold));
                      }
                    ),
                    const SizedBox(width: 4),
                    Icon(Icons.edit, size: 14, color: Theme.of(context).primaryColor),
                  ],
                ),
              ),
            )
          ],
        ),
        Semantics(
          slider: true,
          value: value.toString(),
          onIncrease: () => value < max ? onChanged(value + (max - min) * 0.05) : null,
          onDecrease: () => value > min ? onChanged(value - (max - min) * 0.05) : null,
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  Widget _buildResultRow(String label, double value, {Color? color, bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: isTotal ? 18 : 16, fontWeight: isTotal ? FontWeight.bold : FontWeight.normal, color: Colors.grey.shade700)),
        TweenAnimationBuilder<double>(
          tween: Tween(begin: value, end: value),
          duration: const Duration(milliseconds: 300),
          builder: (context, val, _) {
            return Text(AppFormatters.formatDynamic(val, Localizations.localeOf(context).toString()), style: TextStyle(fontSize: isTotal ? 20 : 16, fontWeight: FontWeight.bold, color: color ?? Colors.black));
          }
        ),
      ],
    );
  }
}
