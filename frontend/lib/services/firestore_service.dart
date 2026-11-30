import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../models/expense_model.dart';
import '../models/goal_model.dart';
import '../models/portfolio_model.dart';
import '../models/budget_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // --- User ---
  Future<UserModel?> getUser(String uid) async {
    var doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }

  Future<void> saveUser(UserModel user) async {
    await _db.collection('users').doc(user.id).set(user.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteUserAccount(String uid) async {
    // Delete subcollections first
    var collections = ['expenses', 'goals', 'portfolio', 'budgets'];
    for (var col in collections) {
      var snapshot = await _db.collection('users').doc(uid).collection(col).get();
      for (var doc in snapshot.docs) {
        await doc.reference.delete();
      }
    }
    // Delete user document
    await _db.collection('users').doc(uid).delete();
  }

  // --- Expenses ---
  Stream<List<ExpenseModel>> streamExpenses(String uid) {
    return _db.collection('users').doc(uid).collection('expenses')
      .orderBy('date', descending: true)
      .snapshots()
      .map((list) => list.docs.map((doc) => ExpenseModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addExpense(String uid, ExpenseModel expense) async {
    var docRef = _db.collection('users').doc(uid).collection('expenses').doc();
    var newExpense = ExpenseModel(
      id: docRef.id,
      category: expense.category,
      amount: expense.amount,
      date: expense.date,
      note: expense.note,
    );
    await docRef.set(newExpense.toMap());
  }

  Future<void> deleteExpense(String uid, String expenseId) async {
    await _db.collection('users').doc(uid).collection('expenses').doc(expenseId).delete();
  }

  // --- Goals ---
  Stream<List<GoalModel>> streamGoals(String uid) {
    return _db.collection('users').doc(uid).collection('goals')
      .snapshots()
      .map((list) => list.docs.map((doc) => GoalModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addGoal(String uid, GoalModel goal) async {
    var docRef = _db.collection('users').doc(uid).collection('goals').doc();
    var newGoal = GoalModel(
      id: docRef.id,
      name: goal.name,
      targetAmount: goal.targetAmount,
      currentAmount: goal.currentAmount,
      deadline: goal.deadline,
    );
    await docRef.set(newGoal.toMap());
  }

  Future<void> updateGoal(String uid, GoalModel goal) async {
    await _db.collection('users').doc(uid).collection('goals').doc(goal.id).update(goal.toMap());
  }

  Future<void> deleteGoal(String uid, String goalId) async {
    await _db.collection('users').doc(uid).collection('goals').doc(goalId).delete();
  }

  // --- Portfolio ---
  Stream<List<PortfolioModel>> streamPortfolio(String uid) {
    return _db.collection('users').doc(uid).collection('portfolio')
      .orderBy('purchaseDate', descending: true)
      .snapshots()
      .map((list) => list.docs.map((doc) => PortfolioModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addPortfolioInvestment(String uid, PortfolioModel inv) async {
    var docRef = _db.collection('users').doc(uid).collection('portfolio').doc();
    var newInv = PortfolioModel(
      id: docRef.id,
      name: inv.name,
      type: inv.type,
      amount: inv.amount,
      purchaseDate: inv.purchaseDate,
      currentAmount: inv.currentAmount,
      expectedReturn: inv.expectedReturn,
    );
    await docRef.set(newInv.toMap());
  }

  Future<void> deletePortfolioInvestment(String uid, String invId) async {
    await _db.collection('users').doc(uid).collection('portfolio').doc(invId).delete();
  }

  // --- Budgets ---
  Stream<List<BudgetModel>> streamBudgets(String uid) {
    return _db.collection('users').doc(uid).collection('budgets')
      .snapshots()
      .map((list) => list.docs.map((doc) => BudgetModel.fromMap(doc.data(), doc.id)).toList());
  }

  Future<void> addBudget(String uid, BudgetModel budget) async {
    var docRef = _db.collection('users').doc(uid).collection('budgets').doc();
    var newBudget = BudgetModel(
      id: docRef.id,
      category: budget.category,
      monthlyLimit: budget.monthlyLimit,
      month: budget.month,
      year: budget.year,
    );
    await docRef.set(newBudget.toMap());
  }

  Future<void> deleteBudget(String uid, String budgetId) async {
    await _db.collection('users').doc(uid).collection('budgets').doc(budgetId).delete();
  }
}
