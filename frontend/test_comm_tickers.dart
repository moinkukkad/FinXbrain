import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  dio.options.headers['User-Agent'] = 'Mozilla/5.0';

  final symbols = ['USDINR=X', 'GC=F', 'SI=F', 'CL=F', 'NG=F', 'HG=F'];
  final query = symbols.join(',');
  try {
    final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=$query&range=1d&interval=1d');
    if (response.data['spark']['result'] != null) {
      final results = response.data['spark']['result'] as List;
      for (var result in results) {
        final sym = result['symbol'];
        final price = result['response'][0]['meta']['regularMarketPrice'];
        final longName = result['response'][0]['meta']['longName'];
        print('$sym ($longName): $price');
      }
    }
  } catch (e) {
    print('Error: $e');
  }
}
