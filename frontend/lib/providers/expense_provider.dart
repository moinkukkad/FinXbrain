import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/expense_model.dart';
import '../services/firestore_service.dart';

class ExpenseProvider with ChangeNotifier {
  List<ExpenseModel> _expenses = [];
  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription? _subscription;

  List<ExpenseModel> get expenses => _expenses;

  void loadExpenses() {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _subscription?.cancel();
    _subscription = _firestoreService.streamExpenses(uid).listen((data) {
      _expenses = data;
      notifyListeners();
    });
  }

  Future<void> addExpense(ExpenseModel expense) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.addExpense(uid, expense);
    }
  }

  Future<void> deleteExpense(String expenseId) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.deleteExpense(uid, expenseId);
    }
  }

  double getTotalSpent() {
    return _expenses.fold(0, (sum, item) => sum + item.amount);
  }

  double getCategorySpent(String category) {
    return _expenses
        .where((e) => e.category.toLowerCase() == category.toLowerCase())
        .fold(0, (sum, item) => sum + item.amount);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
