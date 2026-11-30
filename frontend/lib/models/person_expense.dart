class PersonExpense {
  String id;
  String name;
  double amountPaid;
  double shouldPay;
  double balance; // Positive means they receive, negative means they owe

  PersonExpense({
    required this.id,
    required this.name,
    this.amountPaid = 0.0,
    this.shouldPay = 0.0,
    this.balance = 0.0,
  });
}

class Settlement {
  final String from;
  final String to;
  final double amount;

  Settlement({
    required this.from,
    required this.to,
    required this.amount,
  });

  @override
  String toString() {
    return '$from pays $to \u20B9${amount.toStringAsFixed(0)}';
  }
}
