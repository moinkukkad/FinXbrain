import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  dio.options.headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36';

  final symbolMap = {
    'NIFTY 50': '^NSEI',
    'SENSEX': '^BSESN',
    'BANK NIFTY': '^NSEBANK',
  };

  final rawSymbols = [
    'NIFTY 50', 'SENSEX', 'BANK NIFTY',
    'RELIANCE', 'TCS', 'HDFCBANK', 'INFY', 'ICICIBANK',
    'WIPRO', 'BAJFINANCE', 'ITC', 'SBIN', 'BHARTIARTL',
    'KOTAKBANK', 'LT', 'ASIANPAINT', 'AXISBANK', 'MARUTI',
    'HINDUNILVR', 'SUNPHARMA', 'NTPC', 'POWERGRID'
  ];

  List<String> yahooSymbols = [];
  for (var s in rawSymbols) {
    if (symbolMap.containsKey(s)) {
      yahooSymbols.add(symbolMap[s]!);
    } else {
      yahooSymbols.add('$s.NS');
    }
  }

  try {
    final symbolsQuery = yahooSymbols.join(',');
    print('Querying: $symbolsQuery');
    final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=$symbolsQuery&range=1d&interval=1d');
    
    if (response.data != null && response.data['spark'] != null && response.data['spark']['result'] != null) {
      final results = response.data['spark']['result'] as List;
      for (var result in results) {
        final String ySymbol = result['symbol'] ?? '';
        final responseList = result['response'] as List?;
        if (responseList != null && responseList.isNotEmpty) {
          final meta = responseList[0]['meta'];
          if (meta != null) {
            final double currentPrice = (meta['regularMarketPrice'] ?? 0).toDouble();
            print('$ySymbol: $currentPrice');
          }
        }
      }
    }
  } catch (e) {
    if (e is DioException) {
      print('DioException: ${e.response?.statusCode}');
    } else {
      print('Error: $e');
    }
  }
}
