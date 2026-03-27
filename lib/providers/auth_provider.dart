import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/category_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final CategoryService _categoryService;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _authSubscription;

  AuthProvider({
    AuthService? authService,
    CategoryService? categoryService,
  })  : _authService = authService ?? AuthService(),
        _categoryService = categoryService ?? CategoryService() {
    _listenToAuthChanges();
  }

  // ---------------------------------------------------------------------------
  // Getters
  // ---------------------------------------------------------------------------

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  String? get userId => _currentUser?.uid;

  // ---------------------------------------------------------------------------
  // Auth state stream
  // ---------------------------------------------------------------------------

  void _listenToAuthChanges() {
    _authSubscription = _authService.authStateChanges().listen(
      (UserModel? user) {
        _currentUser = user;
        notifyListeners();
      },
      onError: (Object e) {
        _error = e.toString();
        notifyListeners();
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Public methods
  // ---------------------------------------------------------------------------

  Future<void> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final user = await _authService.signUpWithEmail(
        email,
        password,
        displayName,
      );
      _currentUser = user;

      // Initialize default categories for the new user.
      if (user != null) {
        await _categoryService.initializeDefaultCategories(user.uid);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _clearError();
    try {
      final user = await _authService.signInWithEmail(email, password);
      _currentUser = user;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signInWithGoogle() async {
    _setLoading(true);
    _clearError();
    try {
      final user = await _authService.signInWithGoogle();
      _currentUser = user;

      // When signing in with Google for the first time, initialize defaults.
      if (user != null) {
        await _categoryService.initializeDefaultCategories(user.uid);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.signOut();
      _currentUser = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> resetPassword(String email) async {
    _setLoading(true);
    _clearError();
    try {
      await _authService.resetPassword(email);
    } catch (e) {
      _error = e.toString();
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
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

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }
}
