import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  dio.options.headers['User-Agent'] = 'Mozilla/5.0';

  final symbols = ['GOLD.NS', 'GOLDM.NS', 'GOLD.BO', 'GOLDM.BO', 'GOLD.MCX', 'GOLDM.MCX'];
  final query = symbols.join(',');
  try {
    final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=$query&range=1d&interval=1d');
    if (response.data['spark']['result'] != null) {
      final results = response.data['spark']['result'] as List;
      for (var result in results) {
        final sym = result['symbol'];
        final res = result['response'] as List?;
        if (res != null && res.isNotEmpty && res[0]['meta'] != null) {
          final price = res[0]['meta']['regularMarketPrice'];
          print('$sym: $price');
        } else {
          print('$sym: Not found or empty');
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
