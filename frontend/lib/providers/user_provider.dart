import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class UserProvider with ChangeNotifier {
  UserModel? _user;
  final AuthService _authService = AuthService();
  final FirestoreService _firestoreService = FirestoreService();

  UserModel? get user => _user;
  AuthService get authService => _authService;

  Future<void> login(String email, String password) async {
    _user = await _authService.login(email, password);
    notifyListeners();
  }

  Future<void> signup(String name, String email, String password) async {
    _user = await _authService.signup(name, email, password);
    notifyListeners();
  }

  Future<void> logout() async {
    await _authService.logout();
    _user = null;
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    _user = await _authService.signInWithGoogle();
    notifyListeners();
  }

  Future<void> signInWithApple() async {
    _user = await _authService.signInWithApple();
    notifyListeners();
  }

  Future<void> sendEmailVerification() async {
    await _authService.sendEmailVerification();
  }

  bool get isEmailVerified => _authService.isEmailVerified;

  Future<void> reloadUser() async {
    await _authService.reloadUser();
    notifyListeners();
  }

  Future<void> sendPhoneOTP(String phoneNumber) async {
    await _authService.sendPhoneOTP(phoneNumber);
  }

  Future<void> verifyPhoneOTP(String otp) async {
    await _authService.verifyPhoneOTP(otp);
    // Reload user after phone linking
    await reloadUser();
  }

  Future<void> updateProfile({
    String? name,
    String? dob,
    String? phoneNumber,
    String? gender,
    String? city,
    double? income,
    double? fixedExpenses,
    String? incomeSource,
    String? riskTolerance,
    String? investmentExperience,
    List<String>? financialGoals,
    String? timeframe,
    List<String>? investmentPreferences,
    double? monthlyInvestmentCapacity,
    int? dependents,
    double? existingEMI,
    bool? hasInsurance,
  }) async {
    if (_user != null) {
      _user = UserModel(
        id: _user!.id,
        name: name ?? _user!.name,
        email: _user!.email,
        phoneNumber: phoneNumber ?? _user!.phoneNumber,
        dob: dob ?? _user!.dob,
        gender: gender ?? _user!.gender,
        city: city ?? _user!.city,
        monthlyIncome: income ?? _user!.monthlyIncome,
        fixedExpenses: fixedExpenses ?? _user!.fixedExpenses,
        incomeSource: incomeSource ?? _user!.incomeSource,
        riskTolerance: riskTolerance ?? _user!.riskTolerance,
        investmentExperience: investmentExperience ?? _user!.investmentExperience,
        financialGoals: financialGoals ?? _user!.financialGoals,
        timeframe: timeframe ?? _user!.timeframe,
        investmentPreferences: investmentPreferences ?? _user!.investmentPreferences,
        monthlyInvestmentCapacity: monthlyInvestmentCapacity ?? _user!.monthlyInvestmentCapacity,
        dependents: dependents ?? _user!.dependents,
        existingEMI: existingEMI ?? _user!.existingEMI,
        hasInsurance: hasInsurance ?? _user!.hasInsurance,
      );
      await _firestoreService.saveUser(_user!);
      notifyListeners();
    }
  }

  Future<void> checkCurrentUser() async {
    // Await the first stream event to ensure Firebase has finished loading the cached token from disk
    var fbUser = await _authService.authStateChanges.first;
    if (fbUser != null) {
      _user = await _firestoreService.getUser(fbUser.uid);
      notifyListeners();
    }
  }
}
