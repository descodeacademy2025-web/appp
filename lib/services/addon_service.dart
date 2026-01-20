import '../models/addon_model.dart';
import 'json_storage_service.dart';

/// Service for handling add-ons/extras operations
class AddOnService {
  static const String _addOnsKey = 'addons';

  /// Initialize default add-ons
  Future<void> initializeDefaultAddOns() async {
    final addOnsJson = await JsonStorageService.readJson(key: _addOnsKey);

    if (addOnsJson == null || (addOnsJson is List && addOnsJson.isEmpty)) {
      // Create default add-ons
      final defaultAddOns = [
        AddOn(
          id: 'addon1',
          name: 'Extra Cheese',
          description: 'Extra mozzarella cheese',
          price: 1.5,
        ),
        AddOn(
          id: 'addon2',
          name: 'Bacon Strips',
          description: 'Crispy bacon strips',
          price: 2.0,
        ),
        AddOn(
          id: 'addon3',
          name: 'Additional Sauce',
          description: 'Extra sauce on the side',
          price: 0.5,
        ),
        AddOn(
          id: 'addon4',
          name: 'Pickles',
          description: 'Fresh pickles',
          price: 0.75,
        ),
        AddOn(
          id: 'addon5',
          name: 'Onions',
          description: 'Fresh onions',
          price: 0.5,
        ),
      ];

      await saveAddOns(defaultAddOns);
      print('Initialized default add-ons');
    }
  }

  /// Get all available add-ons
  Future<List<AddOn>> getAddOns() async {
    return await JsonStorageService.readJsonListAs<AddOn>(
      key: _addOnsKey,
      parser: (json) => AddOn.fromJson(json),
    );
  }

  /// Save add-ons to storage
  Future<void> saveAddOns(List<AddOn> addOns) async {
    await JsonStorageService.writeJsonList<AddOn>(
      key: _addOnsKey,
      items: addOns,
      toJson: (addon) => addon.toJson(),
    );
  }

  /// Add a new add-on
  Future<void> addAddOn(AddOn addOn) async {
    final addOns = await getAddOns();
    addOns.add(addOn);
    await saveAddOns(addOns);
  }

  /// Update an add-on
  Future<void> updateAddOn(AddOn addOn) async {
    final addOns = await getAddOns();
    final index = addOns.indexWhere((a) => a.id == addOn.id);
    if (index >= 0) {
      addOns[index] = addOn;
      await saveAddOns(addOns);
    }
  }

  /// Delete an add-on
  Future<void> deleteAddOn(String addOnId) async {
    final addOns = await getAddOns();
    addOns.removeWhere((a) => a.id == addOnId);
    await saveAddOns(addOns);
  }

  /// Get available add-ons only
  Future<List<AddOn>> getAvailableAddOns() async {
    final addOns = await getAddOns();
    return addOns.where((a) => a.isAvailable).toList();
  }
}
