class PortfolioModel {
  final String id;
  final String name;
  final String type;
  final double amount;
  final DateTime purchaseDate;
  final double currentAmount;
  final double expectedReturn;

  PortfolioModel({
    required this.id,
    required this.name,
    required this.type,
    required this.amount,
    required this.purchaseDate,
    required this.currentAmount,
    required this.expectedReturn,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'type': type,
      'amount': amount,
      'purchaseDate': purchaseDate.toIso8601String(),
      'currentAmount': currentAmount,
      'expectedReturn': expectedReturn,
    };
  }

  factory PortfolioModel.fromMap(Map<String, dynamic> map, String id) {
    return PortfolioModel(
      id: id,
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      amount: (map['amount'] ?? 0.0).toDouble(),
      purchaseDate: map['purchaseDate'] != null ? DateTime.parse(map['purchaseDate']) : DateTime.now(),
      currentAmount: (map['currentAmount'] ?? map['amount'] ?? 0.0).toDouble(), // fallback to amount
      expectedReturn: (map['expectedReturn'] ?? 0.0).toDouble(),
    );
  }
}
