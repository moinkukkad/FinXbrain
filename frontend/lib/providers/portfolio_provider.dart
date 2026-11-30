import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/portfolio_model.dart';
import '../services/firestore_service.dart';

class PortfolioProvider with ChangeNotifier {
  List<PortfolioModel> _investments = [];
  final FirestoreService _firestoreService = FirestoreService();
  StreamSubscription? _subscription;

  List<PortfolioModel> get investments => _investments;

  void loadInvestments() {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    _subscription?.cancel();
    _subscription = _firestoreService.streamPortfolio(uid).listen((data) {
      _investments = data;
      notifyListeners();
    });
  }

  Future<void> addInvestment(PortfolioModel inv) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.addPortfolioInvestment(uid, inv);
    }
  }

  Future<void> deleteInvestment(String invId) async {
    String? uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await _firestoreService.deletePortfolioInvestment(uid, invId);
    }
  }

  double getTotalPortfolioValue() {
    return _investments.fold(0, (sum, item) => sum + item.amount);
  }

  double getTotalInvested() {
    return _investments.fold(0, (sum, item) => sum + item.amount);
  }

  double getCurrentValue() {
    return _investments.fold(0, (sum, item) => sum + item.currentAmount);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}
