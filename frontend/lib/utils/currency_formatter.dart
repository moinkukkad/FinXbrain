import 'package:intl/intl.dart';

class CurrencyFormatter {
  static final _numberFormat = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  static String formatINR(double amount) {
    if (amount >= 10000000) return "₹${(amount / 10000000).toStringAsFixed(1)}Cr";
    if (amount >= 100000) return "₹${(amount / 100000).toStringAsFixed(1)}L";
    if (amount >= 1000) return "₹${(amount / 1000).toStringAsFixed(1)}K";
    return _numberFormat.format(amount);
  }

  static String formatExact(double amount) {
    return _numberFormat.format(amount);
  }
}
