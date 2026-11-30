class UserModel {
  final String id;
  final String name;
  final String email;
  final String phoneNumber;
  final String dob;
  final String gender;
  final String city;
  final double monthlyIncome;
  final double fixedExpenses;
  final String incomeSource;
  final String riskTolerance;
  final String investmentExperience;
  final List<String> financialGoals;
  final String timeframe;
  final List<String> investmentPreferences;
  final double monthlyInvestmentCapacity;
  final int dependents;
  final double existingEMI;
  final bool hasInsurance;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phoneNumber,
    required this.dob,
    required this.gender,
    required this.city,
    required this.monthlyIncome,
    required this.fixedExpenses,
    required this.incomeSource,
    required this.riskTolerance,
    required this.investmentExperience,
    required this.financialGoals,
    required this.timeframe,
    required this.investmentPreferences,
    required this.monthlyInvestmentCapacity,
    required this.dependents,
    required this.existingEMI,
    required this.hasInsurance,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phoneNumber': phoneNumber,
      'dob': dob,
      'gender': gender,
      'city': city,
      'monthlyIncome': monthlyIncome,
      'fixedExpenses': fixedExpenses,
      'incomeSource': incomeSource,
      'riskTolerance': riskTolerance,
      'investmentExperience': investmentExperience,
      'financialGoals': financialGoals,
      'timeframe': timeframe,
      'investmentPreferences': investmentPreferences,
      'monthlyInvestmentCapacity': monthlyInvestmentCapacity,
      'dependents': dependents,
      'existingEMI': existingEMI,
      'hasInsurance': hasInsurance,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map, String id) {
    return UserModel(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      dob: map['dob'] ?? '',
      gender: map['gender'] ?? '',
      city: map['city'] ?? '',
      monthlyIncome: (map['monthlyIncome'] ?? 0.0).toDouble(),
      fixedExpenses: (map['fixedExpenses'] ?? 0.0).toDouble(),
      incomeSource: map['incomeSource'] ?? '',
      riskTolerance: map['riskTolerance'] ?? 'Moderate',
      investmentExperience: map['investmentExperience'] ?? '',
      financialGoals: List<String>.from(map['financialGoals'] ?? []),
      timeframe: map['timeframe'] ?? '',
      investmentPreferences: List<String>.from(map['investmentPreferences'] ?? []),
      monthlyInvestmentCapacity: (map['monthlyInvestmentCapacity'] ?? 0.0).toDouble(),
      dependents: map['dependents'] ?? 0,
      existingEMI: (map['existingEMI'] ?? 0.0).toDouble(),
      hasInsurance: map['hasInsurance'] ?? false,
    );
  }
}

