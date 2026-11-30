import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/goal_model.dart';
import '../services/firestore_service.dart';

class GoalProvider with ChangeNotifier {
  List<GoalModel> _goals = [];
  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription? _subscription;

  List<GoalModel> get goals => _goals;

  void loadGoals() {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _subscription?.cancel();
    _subscription = _firestoreService.streamGoals(uid).listen((data) {
      _goals = data;
      notifyListeners();
    });
  }

  Future<void> addGoal(GoalModel goal) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.addGoal(uid, goal);
    }
  }

  Future<void> updateGoal(GoalModel goal) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.updateGoal(uid, goal);
    }
  }

  Future<void> deleteGoal(String goalId) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.deleteGoal(uid, goalId);
    }
  }

  List<double> _projectedWithoutGoals = [];
  List<double> _projectedWithGoals = [];

  List<double> get projectedWithoutGoals => _projectedWithoutGoals;
  List<double> get projectedWithGoals => _projectedWithGoals;

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  Future<void> calculateProjections(double netWorth, double savingsRate, String riskLabel) async {
    // 10-year projection (120 months)
    final int projectionMonths = 120;
    
    double annualRate = 0.08;
    if (riskLabel == "Conservative") annualRate = 0.06;
    if (riskLabel == "Aggressive") annualRate = 0.12;
    double monthlyRate = annualRate / 12;

    double currentWithout = netWorth;
    double currentWith = netWorth;

    List<double> withoutGoals = [];
    List<double> withGoals = [];

    // Offload the math loop slightly just to keep the main thread extremely free, 
    // though in Dart this is fast enough without an Isolate.
    for (int m = 0; m <= projectionMonths; m++) {
      if (m % 12 == 0) {
        withoutGoals.add(currentWithout);
        withGoals.add(currentWith);
      }
      currentWithout = currentWithout * (1 + monthlyRate);
      currentWith = (currentWith * (1 + monthlyRate)) + (savingsRate > 0 ? savingsRate : 0);
    }
    
    _projectedWithoutGoals = withoutGoals;
    _projectedWithGoals = withGoals;
    notifyListeners();
  }
}
