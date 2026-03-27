import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  final CategoryService _categoryService;

  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;
  String? _userId;
  StreamSubscription? _categorySubscription;

  CategoryProvider({
    CategoryService? categoryService,
  }) : _categoryService = categoryService ?? CategoryService();

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  List<CategoryModel> get categories => List.unmodifiable(_categories);

  List<CategoryModel> get expenseCategories =>
      _categories.where((c) => c.type == TransactionType.expense).toList();

  List<CategoryModel> get incomeCategories =>
      _categories.where((c) => c.type == TransactionType.income).toList();

  bool get isLoading => _isLoading;
  String? get error => _error;

  // ---------------------------------------------------------------------------
  // Proxy helper – called by ChangeNotifierProxyProvider
  // ---------------------------------------------------------------------------

  void updateUserId(String? userId) {
    if (_userId == userId) return;
    _userId = userId;
    if (userId != null) {
      loadCategories(userId);
    } else {
      _categories = [];
      _cancelSubscription();
      notifyListeners();
    }
  }

  // ---------------------------------------------------------------------------
  // Loading
  // ---------------------------------------------------------------------------

  Future<void> loadCategories(String userId) async {
    _setLoading(true);
    _clearError();
    _cancelSubscription();
    try {
      _categorySubscription = _categoryService
          .getCategories(userId)
          .listen(
        (categories) {
          _categories = categories;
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

  Future<void> addCategory(CategoryModel category) async {
    _setLoading(true);
    _clearError();
    try {
      await _categoryService.addCategory(category);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateCategory(CategoryModel category) async {
    _setLoading(true);
    _clearError();
    try {
      await _categoryService.updateCategory(category);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    _setLoading(true);
    _clearError();
    try {
      await _categoryService.deleteCategory(categoryId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> initDefaults(String userId) async {
    _setLoading(true);
    _clearError();
    try {
      await _categoryService.initializeDefaultCategories(userId);
    } catch (e) {
      _error = e.toString();
    } finally {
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
    _categorySubscription?.cancel();
    _categorySubscription = null;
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
