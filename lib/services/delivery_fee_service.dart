import '../models/delivery_fee_model.dart';
import 'json_storage_service.dart';

/// Service for handling delivery fee configuration
class DeliveryFeeService {
  static const String _deliveryFeeKey = 'delivery_fee';

  /// Initialize default delivery fee
  Future<void> initializeDeliveryFee() async {
    final feeJson = await JsonStorageService.readJson(key: _deliveryFeeKey);

    if (feeJson == null) {
      // Create default delivery fee
      final defaultFee = DeliveryFee(
        id: 'default',
        baseFee: 3.0,
        minOrderAmount: 10.0,
        freeDeliveryAbove: 50.0,
        isActive: true,
      );

      await saveDeliveryFee(defaultFee);
      print('Initialized default delivery fee');
    }
  }

  /// Get current delivery fee
  Future<DeliveryFee> getDeliveryFee() async {
    final feeJson = await JsonStorageService.readJson(key: _deliveryFeeKey);

    if (feeJson == null) {
      // Return default if not found
      return DeliveryFee(
        id: 'default',
        baseFee: 3.0,
        minOrderAmount: 10.0,
        freeDeliveryAbove: 50.0,
        isActive: true,
      );
    }

    return DeliveryFee.fromJson(feeJson as Map<String, dynamic>);
  }

  /// Save delivery fee
  Future<void> saveDeliveryFee(DeliveryFee fee) async {
    await JsonStorageService.writeJson(
      key: _deliveryFeeKey,
      data: fee.toJson(),
    );
    print('Delivery fee updated: ${fee.baseFee}');
  }

  /// Calculate delivery fee for an order
  Future<double> calculateDeliveryFee(double orderTotal) async {
    final fee = await getDeliveryFee();
    return fee.calculateFee(orderTotal);
  }
}
