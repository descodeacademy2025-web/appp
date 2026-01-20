import 'package:flutter/foundation.dart';
import '../models/addon_model.dart';
import '../services/addon_service.dart';

/// Provider for managing add-ons/extras
class AddOnProvider with ChangeNotifier {
  final AddOnService _addOnService = AddOnService();

  List<AddOn> _addOns = [];
  bool _isLoading = false;
  String? _error;

  // Getters
  List<AddOn> get addOns => _addOns;
  List<AddOn> get availableAddOns => _addOns.where((a) => a.isAvailable).toList();
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Initialize add-ons
  Future<void> initialize() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _addOnService.initializeDefaultAddOns();
      _addOns = await _addOnService.getAddOns();
      _error = null;
    } catch (e) {
      _error = 'Failed to initialize add-ons: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load add-ons
  Future<void> loadAddOns() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _addOns = await _addOnService.getAddOns();
      _error = null;
    } catch (e) {
      _error = 'Failed to load add-ons: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new add-on
  Future<bool> addAddOn(AddOn addOn) async {
    try {
      await _addOnService.addAddOn(addOn);
      _addOns.add(addOn);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add add-on: $e';
      notifyListeners();
      return false;
    }
  }

  /// Update an add-on
  Future<bool> updateAddOn(AddOn addOn) async {
    try {
      await _addOnService.updateAddOn(addOn);
      final index = _addOns.indexWhere((a) => a.id == addOn.id);
      if (index >= 0) {
        _addOns[index] = addOn;
      }
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to update add-on: $e';
      notifyListeners();
      return false;
    }
  }

  /// Delete an add-on
  Future<bool> deleteAddOn(String addOnId) async {
    try {
      await _addOnService.deleteAddOn(addOnId);
      _addOns.removeWhere((a) => a.id == addOnId);
      _error = null;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to delete add-on: $e';
      notifyListeners();
      return false;
    }
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
