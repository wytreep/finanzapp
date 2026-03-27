import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/transaction_model.dart';
import '../services/transaction_service.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionService _transactionService;

  List<TransactionModel> _transactions = [];
  bool _isLoading = false;
  String? _error;
  String? _userId;
  StreamSubscription? _transactionSubscription;

  TransactionProvider({
    TransactionService? transactionService,
  }) : _transactionService = transactionService ?? TransactionService();

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<TransactionModel> get transactions => List.unmodifiable(_transactions);
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpenses => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpenses;

  Map<String, double> get expensesByCategory {
    final map = <String, double>{};
    for (final t in _transactions) {
      if (t.type == TransactionType.expense) {
        map[t.categoryName] = (map[t.categoryName] ?? 0.0) + t.amount;
      }
    }
    return map;
  }

  Map<String, double> get incomesByCategory {
    final map = <String, double>{};
    for (final t in _transactions) {
      if (t.type == TransactionType.income) {
        map[t.categoryName] = (map[t.categoryName] ?? 0.0) + t.amount;
      }
    }
    return map;
  }

  // ---------------------------------------------------------------------------
  // Proxy helper – called by ChangeNotifierProxyProvider
  // ---------------------------------------------------------------------------

  void updateUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    if (userId != null) {
      loadTransactions(userId);
    } else {
      _transactions = [];
      _cancelSubscription();
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Loading methods
  // ---------------------------------------------------------------------------

  Future<void> loadMonthlyTransactions(
    String userId,
    int month,
    int year,
  ) async {
    _setLoading(true);
    _clearError();
    _cancelSubscription();
    try {
      _transactionSubscription = _transactionService
          .getMonthlyTransactions(userId, month, year)
          .listen(
        (transactions) {
          _transactions = transactions;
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

  Future<void> addTransaction(TransactionModel transaction) async {
    _setLoading(true);
    _clearError();
    try {
      await _transactionService.addTransaction(transaction);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    _setLoading(true);
    _clearError();
    try {
      await _transactionService.updateTransaction(transaction);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteTransaction(String transactionId) async {
    if (_userId == null) return;
    _setLoading(true);
    _clearError();
    try {
      await _transactionService.deleteTransaction(_userId!, transactionId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadTransactions(
    String userId, {
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _setLoading(true);
    _clearError();
    _cancelSubscription();
    try {
      _transactionSubscription = _transactionService
          .getTransactions(userId, startDate: startDate, endDate: endDate)
          .listen(
        (transactions) {
          _transactions = transactions;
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
    _transactionSubscription?.cancel();
    _transactionSubscription = null;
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
