import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  dio.options.headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36';

  final symbolsQuery = '^NSEI,^BSESN,^NSEBANK,RELIANCE.NS,TCS.NS,HDFCBANK.NS,INFY.NS,ICICIBANK.NS,TATAMOTORS.NS,WIPRO.NS,BAJFINANCE.NS,ITC.NS,SBIN.NS,BHARTIARTL.NS,KOTAKBANK.NS,LT.NS,ASIANPAINT.NS,AXISBANK.NS,MARUTI.NS,HINDUNILVR.NS,SUNPHARMA.NS,NTPC.NS,POWERGRID.NS';
  try {
    final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=$symbolsQuery&range=1d&interval=1d');
    final results = response.data['spark']['result'] as List;
    for (var result in results) {
      print('Symbol: ${result['symbol']}');
    }
  } catch (e) {
    print('Error: $e');
  }
}
