import 'package:flutter/foundation.dart';
import '../models/delivery_fee_model.dart';
import '../services/delivery_fee_service.dart';

/// Provider for managing delivery fees
class DeliveryFeeProvider with ChangeNotifier {
  final DeliveryFeeService _deliveryFeeService = DeliveryFeeService();

  DeliveryFee? _deliveryFee;
  bool _isLoading = false;
  String? _error;

  // Getters
  DeliveryFee? get deliveryFee => _deliveryFee;
  bool get isLoading => _isLoading;
  String? get error => _error;
  double get baseFee => _deliveryFee?.baseFee ?? 0.0;

  /// Initialize delivery fee
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _deliveryFeeService.initializeDeliveryFee();
      _deliveryFee = await _deliveryFeeService.getDeliveryFee();
      _error = null;
    } catch (e) {
      _error = 'Failed to initialize delivery fee: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load delivery fee
  Future<void> loadDeliveryFee() async {
    try {
      _deliveryFee = await _deliveryFeeService.getDeliveryFee();
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load delivery fee: $e';
      notifyListeners();
    }
  }

  /// Update delivery fee
  Future<bool> updateDeliveryFee(DeliveryFee fee) async {
    try {
      await _deliveryFeeService.saveDeliveryFee(fee);
      _deliveryFee = fee;
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update delivery fee: $e';
      notifyListeners();
      return false;
    }
  }

  /// Calculate delivery fee for an order
  Future<double> calculateDeliveryFee(double orderTotal) async {
    try {
      return await _deliveryFeeService.calculateDeliveryFee(orderTotal);
    } catch (e) {
      _error = 'Failed to calculate delivery fee: $e';
      notifyListeners();
      return _deliveryFee?.baseFee ?? 0.0;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
