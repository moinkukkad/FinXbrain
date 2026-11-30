import 'dart:math';
import '../models/person_expense.dart';

class FinancialFormulas {
  static Map<String, dynamic> calculateSip(double monthlyInvestment, double expectedReturnRate, int years) {
    if (monthlyInvestment <= 0 || expectedReturnRate < 0 || years <= 0) {
      return {'totalInvested': 0.0, 'futureValue': 0.0, 'interestEarned': 0.0};
    }
    
    double monthlyRate = expectedReturnRate / 12 / 100;
    int months = years * 12;
    
    double futureValue = monthlyInvestment * 
                         ((pow(1 + monthlyRate, months) - 1) / monthlyRate) * 
                         (1 + monthlyRate);
                         
    double totalInvested = monthlyInvestment * months;
    double interestEarned = futureValue - totalInvested;
    
    return {
      'totalInvested': totalInvested,
      'futureValue': futureValue,
      'interestEarned': interestEarned,
    };
  }

  static Map<String, dynamic> calculateLumpsum(double initialInvestment, double expectedReturnRate, double years) {
    if (initialInvestment <= 0 || expectedReturnRate < 0 || years <= 0) {
      return {'totalInvested': 0.0, 'futureValue': 0.0, 'interestEarned': 0.0};
    }
    
    double rate = expectedReturnRate / 100;
    double futureValue = initialInvestment * pow((1 + rate), years);
    double interestEarned = futureValue - initialInvestment;
    
    return {
      'totalInvested': initialInvestment,
      'futureValue': futureValue,
      'interestEarned': interestEarned,
    };
  }

  static Map<String, dynamic> calculateEMI(double principal, double annualInterestRate, int years) {
    if (principal <= 0 || annualInterestRate < 0 || years <= 0) {
      return {'emi': 0.0, 'totalInterest': 0.0, 'totalPayment': 0.0};
    }
    
    double monthlyRate = annualInterestRate / 12 / 100;
    int months = years * 12;
    
    double emi = 0.0;
    if (monthlyRate == 0) {
      emi = principal / months;
    } else {
      emi = (principal * monthlyRate * pow(1 + monthlyRate, months)) / 
            (pow(1 + monthlyRate, months) - 1);
    }
    
    double totalPayment = emi * months;
    double totalInterest = totalPayment - principal;
    
    return {
      'emi': emi,
      'totalInterest': totalInterest,
      'totalPayment': totalPayment,
    };
  }

  static Map<String, dynamic> calculateCompoundInterest(double principal, double annualInterestRate, int years, String frequency) {
    if (principal <= 0 || annualInterestRate < 0 || years <= 0) {
      return {'principal': 0.0, 'maturityAmount': 0.0, 'interestEarned': 0.0};
    }
    
    int n = 1;
    switch (frequency) {
      case 'Yearly': n = 1; break;
      case 'Half-Yearly': n = 2; break;
      case 'Quarterly': n = 4; break;
      case 'Monthly': n = 12; break;
      case 'Daily': n = 365; break;
      default: n = 1;
    }
    
    double rate = annualInterestRate / 100;
    double maturityAmount = principal * pow((1 + rate / n), (n * years));
    double interestEarned = maturityAmount - principal;
    
    return {
      'principal': principal,
      'maturityAmount': maturityAmount,
      'interestEarned': interestEarned,
    };
  }

  static Map<String, dynamic> calculateRentVsBuy({
    required double housePrice,
    required double downPayment,
    required double loanInterestRate,
    required int loanTenureYears,
    required double monthlyRent,
    required double annualRentIncreaseRate,
    required double propertyAppreciationRate,
    required double annualMaintenance,
    required double investmentReturnRate,
    required int comparisonPeriodYears,
    required double propertyTaxRate,
    required double upfrontBuyingCostsRate,
  }) {
    // 1. BUYING COST CALCULATION
    double loanAmount = housePrice - downPayment;
    double emi = calculateEMI(loanAmount, loanInterestRate, loanTenureYears)['emi'] ?? 0.0;
    
    // Upfront costs paid at time 0 (stamp duty, reg, brokerage)
    double upfrontCosts = housePrice * (upfrontBuyingCostsRate / 100);
    double totalInitialOutlay = downPayment + upfrontCosts;
    
    // Monthly maintenance
    double monthlyMaintenance = annualMaintenance / 12;
    
    // Amortization tracking
    double remainingLoanBalance = loanAmount;
    double monthlyLoanRate = loanInterestRate / 12 / 100;
    double totalInterestPaid = 0.0;
    
    double currentHouseValue = housePrice;
    double monthlyAppreciationRate = (propertyAppreciationRate / 100) / 12;
    
    // 2. RENTING COST CALCULATION
    // Renter's initial investment is what the buyer paid upfront
    double renterInvestmentPortfolio = totalInitialOutlay; 
    double currentRent = monthlyRent;
    double totalRentPaid = 0.0;
    
    double monthlyInvRate = (investmentReturnRate / 100) / 12;
    
    // 3. MONTH-BY-MONTH SIMULATION
    int totalMonths = comparisonPeriodYears * 12;
    
    for (int m = 1; m <= totalMonths; m++) {
      // BUYER:
      // Pay EMI (interest + principal)
      double interestPayment = 0.0;
      double currentEmi = 0.0;
      if (remainingLoanBalance > 0) {
        currentEmi = emi;
        interestPayment = remainingLoanBalance * monthlyLoanRate;
        double principalPayment = emi - interestPayment;
        remainingLoanBalance -= principalPayment;
        totalInterestPaid += interestPayment;
        if (remainingLoanBalance < 0) remainingLoanBalance = 0; // paid off
      }
      
      // Update house value
      currentHouseValue *= (1 + monthlyAppreciationRate);
      
      // Property tax might increase as house value increases
      double monthlyPropertyTax = (currentHouseValue * (propertyTaxRate / 100)) / 12;
      
      // Total monthly cash outflow for buyer
      double buyerCashOutflow = currentEmi + monthlyMaintenance + monthlyPropertyTax;
      
      // RENTER:
      // Pay rent
      totalRentPaid += currentRent;
      
      // Renter opportunity cost investment
      // Difference in cash flow between Buyer and Renter
      double cashFlowDifference = buyerCashOutflow - currentRent;
      
      // Compound existing portfolio
      renterInvestmentPortfolio *= (1 + monthlyInvRate);
      
      // Add or subtract the cash flow difference
      renterInvestmentPortfolio += cashFlowDifference;
      
      // Annual rent increase
      if (m % 12 == 0) {
        currentRent *= (1 + (annualRentIncreaseRate / 100));
      }
    }
    
    // 4. FINAL WEALTH CALCULATION
    double homeEquity = currentHouseValue - remainingLoanBalance;
    double buyingNetWorth = homeEquity;
    double rentingNetWorth = renterInvestmentPortfolio;
    
    bool buyWins = buyingNetWorth > rentingNetWorth;
    double difference = (buyingNetWorth - rentingNetWorth).abs();
    
    // 5. GENERATE RECOMMENDATION TEXT
    String recommendationText = "";
    String diffStr = '\u20B9${(difference / 100000).toStringAsFixed(1)} Lakh';
    if (buyWins) {
      recommendationText = "Buying is projected to leave you with $diffStr more net wealth after $comparisonPeriodYears years. This is primarily due to property appreciation and building home equity outweighing the opportunity cost of investing your upfront costs. However, if property appreciation falls or investment returns exceed your estimates, renting could become stronger.";
    } else {
      recommendationText = "Renting is projected to leave you with $diffStr more net wealth after $comparisonPeriodYears years. This is primarily because investing your upfront costs (down payment, registration) and monthly savings (from avoiding EMI, maintenance, and property tax) outweighs the equity you'd build in the house over this period.";
    }
    
    return {
      'monthlyEmi': emi,
      'totalInterestPaid': totalInterestPaid,
      'futureHouseValue': currentHouseValue,
      'remainingLoanBalance': remainingLoanBalance,
      'homeEquity': homeEquity,
      'totalRentPaid': totalRentPaid,
      'renterInvestmentPortfolio': renterInvestmentPortfolio,
      'buyingNetWorth': buyingNetWorth,
      'rentingNetWorth': rentingNetWorth,
      'difference': difference,
      'buyWins': buyWins,
      'recommendationText': recommendationText,
    };
  }

  static List<Settlement> calculateExpenseSettlement(List<PersonExpense> expenses) {
    double totalExpense = expenses.fold(0, (sum, item) => sum + item.amountPaid);
    if (expenses.isEmpty || totalExpense == 0) return [];
    
    double equalShare = totalExpense / expenses.length;
    
    List<PersonExpense> debtors = [];
    List<PersonExpense> creditors = [];
    
    for (var person in expenses) {
      person.shouldPay = equalShare;
      person.balance = person.amountPaid - equalShare; // Positive: paid more than share (creditor)
      
      if (person.balance > 0.01) {
        creditors.add(person);
      } else if (person.balance < -0.01) {
        debtors.add(person);
      }
    }
    
    List<Settlement> settlements = [];
    int d = 0;
    int c = 0;
    
    while (d < debtors.length && c < creditors.length) {
      double debt = debtors[d].balance.abs();
      double credit = creditors[c].balance;
      
      double settledAmount = min(debt, credit);
      
      settlements.add(Settlement(
        from: debtors[d].name,
        to: creditors[c].name,
        amount: settledAmount,
      ));
      
      debtors[d].balance += settledAmount; // Moving towards 0
      creditors[c].balance -= settledAmount; // Moving towards 0
      
      if (debtors[d].balance.abs() < 0.01) d++;
      if (creditors[c].balance < 0.01) c++;
    }
    
    return settlements;
  }
}
