import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  dio.options.headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36';

  final rawSymbols = [
    '^NSEI', '^BSESN', '^NSEBANK',
    'RELIANCE.NS', 'TCS.NS', 'HDFCBANK.NS', 'INFY.NS', 'ICICIBANK.NS',
    'WIPRO.NS', 'BAJFINANCE.NS', 'ITC.NS', 'SBIN.NS', 'BHARTIARTL.NS',
    'KOTAKBANK.NS', 'LT.NS', 'ASIANPAINT.NS', 'AXISBANK.NS', 'MARUTI.NS',
    'HINDUNILVR.NS', 'SUNPHARMA.NS', 'NTPC.NS', 'POWERGRID.NS'
  ];

  final chunkSize = 10;
  for (var i = 0; i < rawSymbols.length; i += chunkSize) {
    var chunk = rawSymbols.sublist(i, i + chunkSize > rawSymbols.length ? rawSymbols.length : i + chunkSize);
    var symbolsQuery = chunk.join(',');
    print('Chunk ${i ~/ chunkSize + 1} ($symbolsQuery)');
    try {
      final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=$symbolsQuery&range=1d&interval=1d');
      print('Success!');
    } catch (e) {
      if (e is DioException) {
        print('DioException: ${e.response?.statusCode}');
      } else {
        print('Error: $e');
      }
    }
  }
}
