import 'package:dio/dio.dart';

void main() async {
  final dio = Dio();
  try {
    dio.options.headers['User-Agent'] = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/114.0.0.0 Safari/537.36';
    final response = await dio.get('https://query1.finance.yahoo.com/v7/finance/spark?symbols=^BSESN,^NSEBANK&range=1d&interval=1d');
    print(response.data);
  } catch (e) {
    print('Error: $e');
  }
}
