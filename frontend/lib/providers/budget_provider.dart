import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/budget_model.dart';
import '../services/firestore_service.dart';

class BudgetProvider with ChangeNotifier {
  List<BudgetModel> _budgets = [];
  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription? _subscription;

  List<BudgetModel> get budgets => _budgets;

  void loadBudgets() {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _subscription?.cancel();
    _subscription = _firestoreService.streamBudgets(uid).listen((data) {
      _budgets = data;
      notifyListeners();
    });
  }

  Future<void> addBudget(BudgetModel budget) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.addBudget(uid, budget);
    }
  }

  Future<void> deleteBudget(String budgetId) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.deleteBudget(uid, budgetId);
    }
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
