import '../models/sandwich_model.dart';
import 'json_storage_service.dart';

/// Service for handling sandwich/menu operations
class SandwichService {
  static const String _sandwichesKey = 'sandwiches';

  /// Initialize default sandwiches (for demo purposes)
  Future<void> initializeDefaultSandwiches() async {
    final sandwichesJson = await JsonStorageService.readJson(key: _sandwichesKey);
    
    if (sandwichesJson == null) {
      final defaultSandwiches = [
        Sandwich(
          id: '1',
          name: 'Classic Club',
          description: 'Turkey, bacon, lettuce, tomato, and mayo on toasted bread',
          price: 8.99,
          imageUrl: 'https://images.unsplash.com/photo-1540189549336-e6e99c3679fe?w=400',
          isAvailable: true,
        ),
        Sandwich(
          id: '2',
          name: 'Italian Sub',
          description: 'Ham, salami, pepperoni, provolone, and Italian dressing',
          price: 9.99,
          imageUrl: 'https://images.unsplash.com/photo-1509722747041-616f39b57569?w=400',
          isAvailable: true,
        ),
        Sandwich(
          id: '3',
          name: 'Grilled Chicken',
          description: 'Grilled chicken breast with avocado and chipotle mayo',
          price: 10.99,
          imageUrl: 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?w=400',
          isAvailable: true,
        ),
        Sandwich(
          id: '4',
          name: 'Veggie Delight',
          description: 'Fresh vegetables, hummus, and feta cheese',
          price: 7.99,
          imageUrl: 'https://images.unsplash.com/photo-1539252554453-80ab65ce3586?w=400',
          isAvailable: true,
        ),
        Sandwich(
          id: '5',
          name: 'BBQ Pulled Pork',
          description: 'Slow-cooked pulled pork with BBQ sauce and coleslaw',
          price: 11.99,
          imageUrl: 'https://images.unsplash.com/photo-1544025162-d76694265947?w=400',
          isAvailable: true,
        ),
        Sandwich(
          id: '6',
          name: 'Tuna Salad',
          description: 'Fresh tuna salad with celery and onion',
          price: 8.49,
          imageUrl: 'https://images.unsplash.com/photo-1516714435131-44d6b64dc6a2?w=400',
          isAvailable: true,
        ),
      ];

      await saveSandwiches(defaultSandwiches);
    }
  }

  /// Get all sandwiches
  Future<List<Sandwich>> getSandwiches() async {
    return await JsonStorageService.readJsonListAs<Sandwich>(
      key: _sandwichesKey,
      parser: (json) => Sandwich.fromJson(json),
    );
  }

  /// Get available sandwiches only
  Future<List<Sandwich>> getAvailableSandwiches() async {
    final sandwiches = await getSandwiches();
    return sandwiches.where((s) => s.isAvailable).toList();
  }

  /// Get sandwich by ID
  Future<Sandwich?> getSandwichById(String id) async {
    final sandwiches = await getSandwiches();
    try {
      return sandwiches.firstWhere((s) => s.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Save sandwiches to storage
  Future<void> saveSandwiches(List<Sandwich> sandwiches) async {
    await JsonStorageService.writeJsonList<Sandwich>(
      key: _sandwichesKey,
      items: sandwiches,
      toJson: (sandwich) => sandwich.toJson(),
    );
  }

  /// Add new sandwich
  Future<void> addSandwich(Sandwich sandwich) async {
    final sandwiches = await getSandwiches();
    sandwiches.add(sandwich);
    await saveSandwiches(sandwiches);
  }

  /// Update sandwich
  Future<void> updateSandwich(Sandwich sandwich) async {
    final sandwiches = await getSandwiches();
    final index = sandwiches.indexWhere((s) => s.id == sandwich.id);
    if (index != -1) {
      sandwiches[index] = sandwich;
      await saveSandwiches(sandwiches);
    }
  }

  /// Delete sandwich
  Future<void> deleteSandwich(String id) async {
    final sandwiches = await getSandwiches();
    sandwiches.removeWhere((s) => s.id == id);
    await saveSandwiches(sandwiches);
  }
}
