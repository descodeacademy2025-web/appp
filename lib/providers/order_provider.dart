import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../models/location_model.dart';
import '../services/order_service.dart';
/// Provider for order state management
/// Handles order creation, updates, filtering, and status management
class OrderProvider with ChangeNotifier {
  final OrderService _orderService = OrderService();
  
  List<Order> _orders = [];
  bool _isLoading = false;
  String? _error;
  Order? _selectedOrder;

  // Getters
  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  Order? get selectedOrder => _selectedOrder;
  bool get hasError => _error != null;
  int get totalOrdersCount => _orders.length;

  /// Get orders by status
  List<Order> getOrdersByStatus(OrderStatus status) {
    return _orders.where((order) => order.status == status).toList();
  }

  /// Get pending orders
  List<Order> get pendingOrders => getOrdersByStatus(OrderStatus.pending);

  /// Get active orders (not delivered or cancelled)
  List<Order> get activeOrders {
    return _orders.where((order) =>
        order.status != OrderStatus.delivered &&
        order.status != OrderStatus.cancelled).toList();
  }

  /// Get completed orders
  List<Order> get completedOrders =>
      getOrdersByStatus(OrderStatus.delivered);

  /// Clear error message
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Clear selected order
  void clearSelectedOrder() {
    _selectedOrder = null;
    notifyListeners();
  }

  /// Set selected order
  void setSelectedOrder(Order order) {
    _selectedOrder = order;
    notifyListeners();
  }

  /// Load all orders
  Future<void> loadOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getOrders();
      _error = null;
    } catch (e) {
      _error = 'Failed to load orders: ${e.toString()}';
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load orders by customer ID
  Future<void> loadOrdersByCustomerId(String customerId) async {
    if (customerId.isEmpty) {
      _error = 'Customer ID is required';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getOrdersByCustomerId(customerId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load customer orders: ${e.toString()}';
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load orders by delivery user ID
  Future<void> loadOrdersByDeliveryUserId(String deliveryUserId) async {
    if (deliveryUserId.isEmpty) {
      _error = 'Delivery user ID is required';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getOrdersByDeliveryUserId(deliveryUserId);
      _error = null;
    } catch (e) {
      _error = 'Failed to load delivery orders: ${e.toString()}';
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Load pending orders
  Future<void> loadPendingOrders() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _orderService.getPendingOrders();
      _error = null;
    } catch (e) {
      _error = 'Failed to load pending orders: ${e.toString()}';
      _orders = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create new order
  /// Returns the created order or null if failed
  Future<Order?> createOrder({
    required String customerId,
    required String customerName,
    required String customerPhone,
    required List<CartItem> items,
    required AppLocation deliveryLocation,
    String? customerAddress,
    double? deliveryFee,
    String? notes,
  }) async {
    // Validation
    if (items.isEmpty) {
      _error = 'Order must contain at least one item';
      notifyListeners();
      return null;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final order = await _orderService.createOrder(
        customerId: customerId,
        customerName: customerName,
        customerPhone: customerPhone,
        items: items,
        deliveryLocation: deliveryLocation,
        customerAddress: customerAddress ?? '',
        deliveryFee: deliveryFee ?? 0.0,
        notes: notes,
      );

      // Reload orders to include the new one
      await loadOrders();
      _error = null;
      return order;
    } catch (e) {
      _error = 'Failed to create order: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// Update order status
  /// Returns true if successful, false otherwise
  Future<bool> updateOrderStatus(String orderId, OrderStatus status) async {
    if (orderId.isEmpty) {
      _error = 'Order ID is required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.updateOrderStatus(orderId, status);
      await loadOrders();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to update order status: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> cancelOrder(String orderId) async {
    if (orderId.isEmpty) {
      _error = 'Order ID is required';
      notifyListeners();
      return false;
    }

    final order = getOrderById(orderId);
    if (order == null) {
      _error = 'Order not found';
      notifyListeners();
      return false;
    }

    if (order.status != OrderStatus.pending) {
      _error = 'Can only cancel pending orders';
      notifyListeners();
      return false;
    }

    return updateOrderStatus(orderId, OrderStatus.cancelled);
  }

  /// Assign order to delivery user
  /// Returns true if successful, false otherwise
  Future<bool> assignOrderToDelivery(
    String orderId,
    String deliveryUserId,
    String deliveryUserName,
  ) async {
    if (orderId.isEmpty || deliveryUserId.isEmpty) {
      _error = 'Order ID and delivery user ID are required';
      notifyListeners();
      return false;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _orderService.assignOrderToDelivery(
        orderId,
        deliveryUserId,
        deliveryUserName,
      );
      await loadOrders();
      _error = null;
      return true;
    } catch (e) {
      _error = 'Failed to assign order: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Get order by ID from loaded orders
  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  /// Get order by ID from service (fresh fetch)
  Future<Order?> fetchOrderById(String orderId) async {
    if (orderId.isEmpty) {
      _error = 'Order ID is required';
      notifyListeners();
      return null;
    }

    try {
      final order = await _orderService.getOrderById(orderId);
      if (order != null) {
        _selectedOrder = order;
        notifyListeners();
      }
      return order;
    } catch (e) {
      _error = 'Failed to fetch order: ${e.toString()}';
      notifyListeners();
      return null;
    }
  }

  /// Get completed orders count for delivery user
  Future<int> getCompletedOrdersCount(String deliveryUserId) async {
    if (deliveryUserId.isEmpty) {
      return 0;
    }

    try {
      return await _orderService.getCompletedOrdersCount(deliveryUserId);
    } catch (e) {
      _error = 'Failed to get completed orders count: ${e.toString()}';
      notifyListeners();
      return 0;
    }
  }

  /// Filter orders by status
  List<Order> filterByStatus(OrderStatus status) {
    return getOrdersByStatus(status);
  }

  /// Get new orders (pending) sorted by priority (FCFS - oldest first)
  List<Order> get newOrdersSortedByPriority {
    final newOrders = getOrdersByStatus(OrderStatus.pending);
    newOrders.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return newOrders;
  }

  /// Get orders with delivery (assigned, on the way) sorted by priority (FCFS)
  List<Order> get ordersWithDeliverySortedByPriority {
    final withDelivery = _orders.where((order) =>
        order.status == OrderStatus.assigned ||
        order.status == OrderStatus.onTheWay).toList();
    withDelivery.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return withDelivery;
  }

  /// Get completed orders (delivered or cancelled) sorted by latest first
  List<Order> get completedOrdersSortedByLatest {
    final completed = _orders.where((order) =>
        order.status == OrderStatus.delivered ||
        order.status == OrderStatus.cancelled).toList();
    completed.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return completed;
  }

  /// Filter orders by date range
  List<Order> filterByDateRange(DateTime start, DateTime end) {
    return _orders.where((order) {
      return order.createdAt.isAfter(start) && order.createdAt.isBefore(end);
    }).toList();
  }

  /// Sort orders by date (newest first)
  List<Order> get sortedByDate {
    final sorted = List<Order>.from(_orders);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  /// Sort orders by date (oldest first) - FCFS
  List<Order> get sortedByDateFCFS {
    final sorted = List<Order>.from(_orders);
    sorted.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return sorted;
  }

  /// Sort orders by total price (highest first)
  List<Order> get sortedByPrice {
    final sorted = List<Order>.from(_orders);
    sorted.sort((a, b) => b.totalPrice.compareTo(a.totalPrice));
    return sorted;
  }

  /// Get total revenue from all orders
  double get totalRevenue {
    return completedOrders.fold<double>(
      0.0,
      (sum, order) => sum + order.totalPrice,
    );
  }

  /// Refresh orders (reload from service)
  Future<void> refresh() async {
    await loadOrders();
  }
}
