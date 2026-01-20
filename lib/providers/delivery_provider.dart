import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/order_model.dart';
import '../services/auth_service.dart';
import '../services/order_service.dart';

/// Statistics model for delivery user performance
class DeliveryStats {
  final String deliveryUserId;
  final String deliveryUserName;
  final int totalOrdersDelivered;
  final int totalOrdersInProgress;
  final int totalOrdersCancelled;
  final double totalEarnings;
  final double averageDeliveryTime;
  final int totalActiveOrders;

  DeliveryStats({
    required this.deliveryUserId,
    required this.deliveryUserName,
    this.totalOrdersDelivered = 0,
    this.totalOrdersInProgress = 0,
    this.totalOrdersCancelled = 0,
    this.totalEarnings = 0.0,
    this.averageDeliveryTime = 0.0,
    this.totalActiveOrders = 0,
  });

  /// Calculate total orders
  int get totalOrders => totalOrdersDelivered + totalOrdersInProgress + totalOrdersCancelled;

  @override
  String toString() {
    return 'DeliveryStats(user: $deliveryUserName, delivered: $totalOrdersDelivered, inProgress: $totalOrdersInProgress, earnings: \$$totalEarnings)';
  }
}

/// Provider for delivery user management and statistics
/// Handles delivery personnel management, performance tracking, and order assignments
class DeliveryProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  final OrderService _orderService = OrderService();

  List<User> _deliveryUsers = [];
  bool _isLoading = false;
  String? _error;
  Map<String, DeliveryStats> _deliveryStats = {};
  User? _selectedDeliveryUser;

  // Getters
  List<User> get deliveryUsers => _deliveryUsers;
  List<User> get activeDeliveryUsers =>
      _deliveryUsers.where((user) => user.isActive == true).toList();
  List<User> get inactiveDeliveryUsers =>
      _deliveryUsers.where((user) => user.isActive == false).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasError => _error != null;
  User? get selectedDeliveryUser => _selectedDeliveryUser;
  Map<String, DeliveryStats> get deliveryStats => _deliveryStats;
  int get totalDeliveryUsers => _deliveryUsers.length;
  int get activeDeliveryUsersCount => activeDeliveryUsers.length;

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear selected delivery user
  void clearSelectedDeliveryUser() {
    _selectedDeliveryUser = null;
    notifyListeners();
  }

  /// Load all delivery users
  Future<void> loadDeliveryUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _deliveryUsers = await _authService.getDeliveryUsers();
      await _loadAllDeliveryStats();
      _error = null;
    } catch (e) {
      _error = 'Failed to load delivery users: ${e.toString()}';
      _deliveryUsers = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create new delivery user account
  Future<bool> createDeliveryUser({
    required String name,
    required String email,
    required String password,
    required String phone,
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
    if (password.trim().isEmpty || password.length < 6) {
      _error = 'Password must be at least 6 characters';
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
      final success = await _authService.createDeliveryUser(
        name: name.trim(),
        email: email.trim(),
        password: password,
        phone: phone.trim(),
      );

      if (success) {
        await loadDeliveryUsers();
        _error = null;
        return true;
      } else {
        _error = 'Failed to create delivery user';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Error creating delivery user: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Enable delivery user
  Future<bool> enableDeliveryUser(String deliveryUserId) async {
    if (deliveryUserId.isEmpty) {
      _error = 'Delivery user ID is required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.setDeliveryUserActive(deliveryUserId, true);
      await loadDeliveryUsers();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to enable delivery user: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Disable delivery user
  Future<bool> disableDeliveryUser(String deliveryUserId) async {
    if (deliveryUserId.isEmpty) {
      _error = 'Delivery user ID is required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.setDeliveryUserActive(deliveryUserId, false);
      await loadDeliveryUsers();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to disable delivery user: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete delivery user
  Future<bool> deleteDeliveryUser(String deliveryUserId) async {
    if (deliveryUserId.isEmpty) {
      _error = 'Delivery user ID is required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _authService.deleteDeliveryUser(deliveryUserId);
      await loadDeliveryUsers();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to delete delivery user: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Get delivery user by ID
  User? getDeliveryUserById(String deliveryUserId) {
    try {
      return _deliveryUsers.firstWhere((user) => user.id == deliveryUserId);
    } catch (e) {
      return null;
    }
  }

  /// Set selected delivery user and load their stats
  Future<void> selectDeliveryUser(String deliveryUserId) async {
    _selectedDeliveryUser = getDeliveryUserById(deliveryUserId);
    if (_selectedDeliveryUser != null) {
      await _loadDeliveryStats(deliveryUserId);
    }
    notifyListeners();
  }

  /// Get delivery stats for a specific user
  DeliveryStats? getDeliveryStats(String deliveryUserId) {
    return _deliveryStats[deliveryUserId];
  }

  /// Load all delivery stats
  Future<void> _loadAllDeliveryStats() async {
    _deliveryStats.clear();

    try {
      for (final user in _deliveryUsers) {
        await _loadDeliveryStats(user.id);
      }
    } catch (e) {
      _error = 'Failed to load delivery statistics: ${e.toString()}';
    }
  }

  /// Load stats for single delivery user
  Future<void> _loadDeliveryStats(String deliveryUserId) async {
    try {
      final orders = await _orderService.getOrdersByDeliveryUserId(deliveryUserId);
      final user = getDeliveryUserById(deliveryUserId);

      int delivered = 0;
      int inProgress = 0;
      int cancelled = 0;
      double earnings = 0.0;

      for (final order in orders) {
        switch (order.status) {
          case OrderStatus.delivered:
            delivered++;
            earnings += order.totalPrice;
            break;
          case OrderStatus.onTheWay:
            inProgress++;
            break;
          case OrderStatus.cancelled:
            cancelled++;
            break;
          default:
            break;
        }
      }

      _deliveryStats[deliveryUserId] = DeliveryStats(
        deliveryUserId: deliveryUserId,
        deliveryUserName: user?.name ?? 'Unknown',
        totalOrdersDelivered: delivered,
        totalOrdersInProgress: inProgress,
        totalOrdersCancelled: cancelled,
        totalEarnings: earnings,
        totalActiveOrders: inProgress,
      );
    } catch (e) {
      _error = 'Failed to load stats for user $deliveryUserId: ${e.toString()}';
    }
  }

  /// Get top performing delivery users (by delivered orders)
  List<DeliveryStats> getTopPerformers({int limit = 5}) {
    final statsList = _deliveryStats.values.toList();
    statsList.sort((a, b) => b.totalOrdersDelivered.compareTo(a.totalOrdersDelivered));
    return statsList.take(limit).toList();
  }

  /// Get delivery user with most earnings
  DeliveryStats? getTopEarner() {
    if (_deliveryStats.isEmpty) return null;

    DeliveryStats? topEarner;
    for (final stats in _deliveryStats.values) {
      if (topEarner == null || stats.totalEarnings > topEarner.totalEarnings) {
        topEarner = stats;
      }
    }
    return topEarner;
  }

  /// Get average earnings per delivery user
  double getAverageEarnings() {
    if (_deliveryStats.isEmpty) return 0.0;
    final total = _deliveryStats.values.fold<double>(
      0.0,
      (sum, stats) => sum + stats.totalEarnings,
    );
    return total / _deliveryStats.length;
  }

  /// Get average deliveries per user
  double getAverageDeliveries() {
    if (_deliveryStats.isEmpty) return 0.0;
    final total = _deliveryStats.values.fold<int>(
      0,
      (sum, stats) => sum + stats.totalOrdersDelivered,
    );
    return total / _deliveryStats.length;
  }

  /// Get total earnings across all delivery users
  double getTotalEarnings() {
    return _deliveryStats.values.fold<double>(
      0.0,
      (sum, stats) => sum + stats.totalEarnings,
    );
  }

  /// Get total delivered orders
  int getTotalDeliveredOrders() {
    return _deliveryStats.values.fold<int>(
      0,
      (sum, stats) => sum + stats.totalOrdersDelivered,
    );
  }

  /// Get all delivery stats sorted by delivered orders
  List<DeliveryStats> getAllStatsSorted() {
    final statsList = _deliveryStats.values.toList();
    statsList.sort((a, b) => b.totalOrdersDelivered.compareTo(a.totalOrdersDelivered));
    return statsList;
  }
}
