import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';

/// Provider for authentication state management
/// Handles user authentication, login, logout, and user management
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  
  User? _currentUser;
  bool _isLoading = false;
  String? _error;
  List<User> _deliveryUsers = [];

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;
  UserRole? get userRole => _currentUser?.role;
  List<User> get deliveryUsers => _deliveryUsers;
  bool get hasError => _error != null;

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Initialize provider and load current user
  /// Should be called when app starts
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.initializeDefaultUsers();
      
      _currentUser = await _authService.getCurrentUser();
      
      if (_currentUser == null) {
        final credentials = await _authService.getRememberMeCredentials();
        if (credentials != null && credentials['email']!.isNotEmpty) {
          await login(credentials['email']!, credentials['password']!);
        }
      }
      
      _error = null;
    } catch (e) {
      _error = 'Failed to initialize: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Login user (for admin and delivery)
  /// Returns true if login successful, false otherwise
  Future<bool> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    print('DEBUG: Login called with rememberMe=$rememberMe');
    if (email.isEmpty || password.isEmpty) {
      _error = 'Email and password are required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.login(email.trim(), password);
      if (user != null) {
        _currentUser = user;
        if (rememberMe) {
          print('DEBUG: Saving Remember Me credentials');
          await _authService.saveRememberMeCredentials(
            email: email.trim(),
            password: password,
          );
        }
        _error = null;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = 'Invalid email or password';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Login failed: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Create customer account
  /// Returns true if account created successfully, false otherwise
  Future<bool> createCustomer({
    required String name,
    required String email,
    required String phone,
    bool rememberMe = false,
  }) async {
    // Validation
    if (name.trim().isEmpty) {
      _error = 'Name is required';
      notifyListeners();
      return false;
    }
    if (email.trim().isEmpty || !email.contains('@')) {
      _error = 'Valid email is required';
      notifyListeners();
      return false;
    }
    if (phone.trim().isEmpty) {
      _error = 'Phone number is required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _authService.createCustomer(
        name: name.trim(),
        email: email.trim(),
        phone: phone.trim(),
      );
      _currentUser = user;
      if (rememberMe) {
        await _authService.saveRememberMeCredentials(
          email: email.trim(),
          password: email.trim(),
        );
      }
      _error = null;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to create account: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Logout current user
  Future<void> logout() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.logout();
      await _authService.clearRememberMeCredentials();
      _currentUser = null;
      _error = null;
    } catch (e) {
      _error = 'Logout failed: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Get delivery users (for admin)
  /// Loads and caches delivery users list
  Future<void> loadDeliveryUsers() async {
    try {
      _deliveryUsers = await _authService.getDeliveryUsers();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load delivery users: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Refresh current user data
  Future<void> refreshCurrentUser() async {
    try {
      _currentUser = await _authService.getCurrentUser();
      notifyListeners();
    } catch (e) {
      _error = 'Failed to refresh user data: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Check if user has specific role
  bool hasRole(UserRole role) {
    return _currentUser?.role == role;
  }

  /// Check if user is admin
  bool get isAdmin => hasRole(UserRole.admin);

  /// Check if user is customer
  bool get isCustomer => hasRole(UserRole.customer);

  /// Check if user is delivery
  bool get isDelivery => hasRole(UserRole.delivery);

  /// Reset authentication data (for debugging)
  Future<void> resetAuthData() async {
    try {
      await _authService.resetAndReinitialize();
      _currentUser = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to reset data: ${e.toString()}';
      notifyListeners();
    }
  }
}
