import 'package:flutter/foundation.dart';
import '../models/sandwich_model.dart';
import '../services/sandwich_service.dart';

/// Provider for sandwich/menu state management
class SandwichProvider with ChangeNotifier {
  final SandwichService _sandwichService = SandwichService();
  List<Sandwich> _sandwiches = [];
  bool _isLoading = false;

  List<Sandwich> get sandwiches => _sandwiches;
  List<Sandwich> get availableSandwiches =>
      _sandwiches.where((s) => s.isAvailable).toList();
  bool get isLoading => _isLoading;

  /// Initialize provider and load sandwiches
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    await _sandwichService.initializeDefaultSandwiches();
    _sandwiches = await _sandwichService.getSandwiches();

    _isLoading = false;
    notifyListeners();
  }

  /// Load sandwiches
  Future<void> loadSandwiches() async {
    _isLoading = true;
    notifyListeners();

    _sandwiches = await _sandwichService.getSandwiches();

    _isLoading = false;
    notifyListeners();
  }

  /// Add new sandwich
  Future<void> addSandwich(Sandwich sandwich) async {
    await _sandwichService.addSandwich(sandwich);
    await loadSandwiches();
  }

  /// Update sandwich
  Future<void> updateSandwich(Sandwich sandwich) async {
    await _sandwichService.updateSandwich(sandwich);
    await loadSandwiches();
  }

  /// Delete sandwich
  Future<void> deleteSandwich(String id) async {
    await _sandwichService.deleteSandwich(id);
    await loadSandwiches();
  }

  /// Get sandwich by ID
  Sandwich? getSandwichById(String id) {
    try {
      return _sandwiches.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }
}

