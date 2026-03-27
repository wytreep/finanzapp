import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/budget_model.dart';
import '../services/budget_service.dart';

class BudgetProvider extends ChangeNotifier {
  final BudgetService _budgetService;

  List<BudgetModel> _budgets = [];
  bool _isLoading = false;
  String? _error;
  String? _userId;
  StreamSubscription? _budgetSubscription;

  BudgetProvider({
    BudgetService? budgetService,
  }) : _budgetService = budgetService ?? BudgetService();

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<BudgetModel> get budgets => List.unmodifiable(_budgets);
  bool get isLoading => _isLoading;
  String? get error => _error;

  // ---------------------------------------------------------------------------
  // Proxy helper – called by ChangeNotifierProxyProvider
  // ---------------------------------------------------------------------------

  void updateUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    if (userId != null) {
      final now = DateTime.now();
      loadBudgets(userId, now.month, now.year);
    } else {
      _budgets = [];
      _cancelSubscription();
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  Future<void> loadBudgets(String userId, int month, int year) async {
    _setLoading(true);
    _clearError();
    _cancelSubscription();
    try {
      _budgetSubscription = _budgetService
          .getBudgets(userId, month, year)
          .listen(
        (budgets) {
          _budgets = budgets;
          _isLoading = false;
          notifyListeners();
        },
        onError: (Object e) {
          _error = e.toString();
          _isLoading = false;
          notifyListeners();
        },
      );
    } catch (e) {
      _error = e.toString();
      _setLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------------

  Future<void> setBudget(BudgetModel budget) async {
    _setLoading(true);
    _clearError();
    try {
      await _budgetService.setBudget(budget);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateBudget(BudgetModel budget) async {
    _setLoading(true);
    _clearError();
    try {
      await _budgetService.updateBudget(budget);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteBudget(String budgetId) async {
    _setLoading(true);
    _clearError();
    try {
      await _budgetService.deleteBudget(budgetId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Budget alerts
  // ---------------------------------------------------------------------------

  /// Returns a list of budgets where spending has exceeded the limit.
  List<BudgetModel> checkBudgetAlerts() {
    return _budgets.where((b) => b.isOverBudget).toList();
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  void _cancelSubscription() {
    _budgetSubscription?.cancel();
    _budgetSubscription = null;
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _cancelSubscription();
    super.dispose();
  }
}
