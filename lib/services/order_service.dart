import 'package:uuid/uuid.dart';
import '../models/location_model.dart';
import '../models/order_model.dart';
import '../models/addon_model.dart';
import 'json_storage_service.dart';

/// Service for handling order operations
class OrderService {
  static const String _ordersKey = 'orders';
  final Uuid _uuid = const Uuid();

  /// Get all orders
  Future<List<Order>> getOrders() async {
    return await JsonStorageService.readJsonListAs<Order>(
      key: _ordersKey,
      parser: (json) => Order.fromJson(json),
    );
  }

  /// Save orders to storage
  Future<void> saveOrders(List<Order> orders) async {
    await JsonStorageService.writeJsonList<Order>(
      key: _ordersKey,
      items: orders,
      toJson: (order) => order.toJson(),
    );
  }

  /// Create new order
  Future<Order> createOrder({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required List<CartItem> items,
    required AppLocation deliveryLocation,
    required String customerAddress,
    List<OrderAddOn> addOns = const [],
    double deliveryFee = 0.0,
    String? notes,
  }) async {
    final orders = await getOrders();
    
    final itemsTotal = items.fold<double>(
      0.0,
      (sum, item) => sum + item.totalPrice,
    );

    final addOnsTotal = addOns.fold<double>(
      0.0,
      (sum, addon) => sum + addon.totalPrice,
    );

    final totalPrice = itemsTotal + addOnsTotal + deliveryFee;

    final order = Order(
      id: _uuid.v4(),
      customerId: customerId,
      customerName: customerName,
      customerPhone: customerPhone,
      items: items,
      addOns: addOns,
      itemsTotal: itemsTotal,
      addOnsTotal: addOnsTotal,
      deliveryFee: deliveryFee,
      totalPrice: totalPrice,
      deliveryLocation: deliveryLocation,
      customerAddress: customerAddress,
      status: OrderStatus.pending,
      createdAt: DateTime.now(),
      notes: notes,
    );

    orders.add(order);
    await saveOrders(orders);
    return order;
  }

  /// Get orders by customer ID
  Future<List<Order>> getOrdersByCustomerId(String customerId) async {
    final orders = await getOrders();
    return orders.where((order) => order.customerId == customerId).toList();
  }

  /// Get orders by delivery user ID
  Future<List<Order>> getOrdersByDeliveryUserId(String deliveryUserId) async {
    final orders = await getOrders();
    return orders
        .where((order) => order.deliveryUserId == deliveryUserId)
        .toList();
  }

  /// Get pending orders
  Future<List<Order>> getPendingOrders() async {
    final orders = await getOrders();
    return orders
        .where((order) => order.status == OrderStatus.pending)
        .toList();
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, OrderStatus status) async {
    final orders = await getOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      orders[index] = orders[index].copyWith(
        status: status,
        updatedAt: DateTime.now(),
      );
      await saveOrders(orders);
    }
  }

  /// Assign order to delivery user
  Future<void> assignOrderToDelivery(
    String orderId,
    String deliveryUserId,
    String deliveryUserName,
  ) async {
    final orders = await getOrders();
    final index = orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      orders[index] = orders[index].copyWith(
        deliveryUserId: deliveryUserId,
        deliveryUserName: deliveryUserName,
        status: OrderStatus.assigned,
        updatedAt: DateTime.now(),
      );
      await saveOrders(orders);
    }
  }

  /// Get order by ID
  Future<Order?> getOrderById(String orderId) async {
    final orders = await getOrders();
    try {
      return orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  /// Get completed orders count for delivery user
  Future<int> getCompletedOrdersCount(String deliveryUserId) async {
    final orders = await getOrdersByDeliveryUserId(deliveryUserId);
    return orders
        .where((order) => order.status == OrderStatus.delivered)
        .length;
  }
}
