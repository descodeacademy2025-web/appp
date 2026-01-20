import 'package:flutter/foundation.dart';
import '../models/location_model.dart';
import '../services/location_service.dart';

/// Provider for location state management
class LocationProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();
  AppLocation? _currentLocation;
  bool _isLoading = false;
  String? _error;

  AppLocation? get currentLocation => _currentLocation;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasLocation => _currentLocation != null;

  /// Get current location
  Future<bool> getCurrentLocation() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _currentLocation = await _locationService.getCurrentLocation();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Set location manually (for testing or when GPS is unavailable)
  void setLocation(AppLocation location) {
    _currentLocation = location;
    _error = null;
    notifyListeners();
  }

  /// Clear location
  void clearLocation() {
    _currentLocation = null;
    _error = null;
    notifyListeners();
  }
}

