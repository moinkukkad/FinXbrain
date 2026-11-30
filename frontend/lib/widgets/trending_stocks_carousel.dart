import 'package:flutter/material.dart';
import 'package:yahoo_finance_data_reader/yahoo_finance_data_reader.dart';
import 'package:dio/dio.dart';
import 'dart:math' as math;

class TrendingStocksCarousel extends StatefulWidget {
  const TrendingStocksCarousel({super.key});

  @override
  State<TrendingStocksCarousel> createState() => _TrendingStocksCarouselState();
}

class _TrendingStocksCarouselState extends State<TrendingStocksCarousel> {
  final List<String> _symbols = [
    'RELIANCE.NS', 'TCS.NS', 'HDFCBANK.NS', 'INFY.NS',
    'ICICIBANK.NS', 'SBIN.NS', 'ITC.NS', 'BHARTIARTL.NS',
    'LT.NS', 'HINDUNILVR.NS'
  ];
  final Map<String, Map<String, dynamic>> _stockData = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchStocks();
  }

  Future<void> _fetchStocks() async {
    final dio = Dio();
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        options.path = 'https://corsproxy.io/?${options.path}';
        return handler.next(options);
      },
    ));

    // Fetch all symbols in parallel
    final fetchTasks = _symbols.map((symbol) async {
      try {
        final response = await YahooFinanceDailyReader(dio: dio).getDailyDTOs(symbol);
        final data = response.candlesData;
        if (data.isNotEmpty && data.length >= 20) {
          final latest = data.last;
          final previous = data[data.length - 2];
          
          double change = latest.close - previous.close;
          double changePercent = (change / previous.close) * 100;
          
          List<double> closes = data.sublist(data.length - 30).map((e) => e.close).toList();
          List<double> dailyReturns = [];
          for (int i = 1; i < closes.length; i++) {
            dailyReturns.add((closes[i] - closes[i - 1]) / closes[i - 1]);
          }

          double sumReturns = dailyReturns.fold(0, (sum, item) => sum + item);
          double avgReturn = sumReturns / dailyReturns.length;
          double sumSquaredDiffs = 0;
          for (double r in dailyReturns) {
            sumSquaredDiffs += (r - avgReturn) * (r - avgReturn);
          }
          
          double variance = sumSquaredDiffs / (dailyReturns.length - 1);
          double dailyStdDev = math.sqrt(variance);
          double vol = dailyStdDev * math.sqrt(252);
          
          String riskProfile;
          if (vol > 0.35) {
            riskProfile = 'High Vol';
          } else if (vol < 0.20) {
            riskProfile = 'Low Vol';
          } else {
            riskProfile = 'Med Vol';
          }

          return {
            'symbol': symbol,
            'name': symbol.replaceAll('.NS', ''),
            'price': latest.close,
            'change': change,
            'changePercent': changePercent,
            'riskProfile': riskProfile,
          };
        }
      } catch (e) {
        debugPrint("Failed to fetch $symbol: $e");
      }
      return null;
    });

    final results = await Future.wait(fetchTasks);

    if (mounted) {
      setState(() {
        for (var result in results) {
          if (result != null) {
            _stockData[result['symbol'] as String] = result;
          }
        }
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.0),
          child: Text(
            'Market Overview',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF0F172A)),
          ),
        ),
        const SizedBox(height: 16),
        if (_isLoading)
          const SizedBox(
            height: 140,
            child: Center(child: CircularProgressIndicator()),
          )
        else if (_stockData.isEmpty)
          const SizedBox(
            height: 140,
            child: Center(child: Text("Failed to load stock data")),
          )
        else
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Column(
              children: [
                // Header row
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      const Expanded(flex: 3, child: Text('COMPANY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF757575)))),
                      Expanded(flex: 2, child: Container(alignment: Alignment.centerRight, child: const Text('PRICE (₹)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF757575))))),
                      Expanded(flex: 2, child: Container(alignment: Alignment.centerRight, child: const Text('RETURNS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF757575))))),
                    ],
                  ),
                ),
                Divider(height: 1, color: Colors.grey.shade200),
                // List Items
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _symbols.length,
                  separatorBuilder: (context, index) => Divider(height: 1, color: Colors.grey.shade100, indent: 16, endIndent: 16),
                  itemBuilder: (context, index) {
                    final symbol = _symbols[index];
                    final data = _stockData[symbol];
                    if (data == null) return const SizedBox();

                    bool isPositive = data['change'] >= 0;
                    
                    // Simple logic to convert Risk into a 5-star visual like the Mint app
                    int starCount = data['riskProfile'] == 'Low Vol' ? 5 : (data['riskProfile'] == 'Med Vol' ? 4 : 3);

                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Column 1: Name and Stars
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  data['name'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF0F172A)),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: List.generate(5, (i) => Icon(
                                    i < starCount ? Icons.star : Icons.star_border, 
                                    color: Colors.amber.shade400, 
                                    size: 12
                                  )),
                                ),
                              ],
                            ),
                          ),
                          // Column 2: Price
                          Expanded(
                            flex: 2,
                            child: Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '₹${data['price'].toStringAsFixed(2)}',
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF334155)),
                              ),
                            ),
                          ),
                          // Column 3: Returns
                          Expanded(
                            flex: 2,
                            child: Container(
                              alignment: Alignment.centerRight,
                              child: Text(
                                '${isPositive ? '+' : ''}${data['changePercent'].toStringAsFixed(2)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isPositive ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
      ],
    );
  }
}
