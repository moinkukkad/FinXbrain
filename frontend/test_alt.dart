import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  dio.options.headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36';

  final symbols = ['TATAMOTORS.BO', 'ZOMATO.NS'];
  
  for (var sym in symbols) {
    try {
      final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=$sym&range=1d&interval=1d');
      print('$sym: Success');
    } catch (e) {
      if (e is DioException) {
        print('$sym: Error ${e.response?.statusCode}');
      } else {
        print('$sym: Error $e');
      }
    }
  }
}
