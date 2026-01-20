import '../models/order_model.dart';
import 'package:intl/intl.dart';

/// Utility class for grouping orders by date
/// Provides helper methods for organizing and formatting orders
class OrderGroupingUtils {
  /// Group orders by their creation date
  /// Returns a LinkedHashMap maintaining insertion order (chronological)
  static Map<String, List<Order>> groupOrdersByDate(List<Order> orders) {
    final Map<String, List<Order>> groupedOrders = {};
    
    // Sort orders by creation date (newest first)
    final sortedOrders = List<Order>.from(orders)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    for (final order in sortedOrders) {
      final dateKey = _getDateKey(order.createdAt);
      
      if (groupedOrders.containsKey(dateKey)) {
        groupedOrders[dateKey]!.add(order);
      } else {
        groupedOrders[dateKey] = [order];
      }
    }

    return groupedOrders;
  }

  /// Get a date key for grouping
  /// Returns "Today", "Yesterday", or formatted date like "Jan 15, 2026"
  static String _getDateKey(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final date = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (date == today) {
      return 'Today';
    } else if (date == yesterday) {
      return 'Yesterday';
    } else {
      // Format as "Jan 15, 2026"
      return DateFormat('MMM dd, yyyy').format(dateTime);
    }
  }

  /// Get display text for a date key
  /// Used to show in UI
  static String getDateDisplayText(String dateKey) {
    if (dateKey == 'Today' || dateKey == 'Yesterday') {
      return dateKey;
    }
    // Already formatted
    return dateKey;
  }

  /// Get the sort order for date keys
  /// Ensures "Today" and "Yesterday" appear first, then dates in reverse chronological order (newest first)
  static int getDateKeySortIndex(String dateKey) {
    if (dateKey == 'Today') return 0;
    if (dateKey == 'Yesterday') return 1;
    
    // For other dates, try to parse and sort chronologically (newest first)
    try {
      final date = DateFormat('MMM dd, yyyy').parse(dateKey);
      // Return negative milliseconds so newer dates come first (smaller values first in sort)
      return (date.millisecondsSinceEpoch ~/ 1000000).toInt() * -1;
    } catch (e) {
      return 999; // Default if parsing fails
    }
  }

  /// Calculate total revenue from orders
  static double calculateTotalRevenue(List<Order> orders) {
    return orders.fold<double>(0.0, (sum, order) => sum + order.totalPrice);
  }

  /// Calculate total number of orders
  static int getTotalOrdersCount(List<Order> orders) {
    return orders.length;
  }

  /// Calculate total orders by status
  static int getOrdersCountByStatus(List<Order> orders, OrderStatus status) {
    return orders.where((order) => order.status == status).length;
  }

  /// Calculate average order value
  static double getAverageOrderValue(List<Order> orders) {
    if (orders.isEmpty) return 0.0;
    return calculateTotalRevenue(orders) / orders.length;
  }

  /// Get orders statistics summary
  static OrderStatistics getOrderStatistics(List<Order> orders) {
    return OrderStatistics(
      totalOrders: getTotalOrdersCount(orders),
      totalRevenue: calculateTotalRevenue(orders),
      averageOrderValue: getAverageOrderValue(orders),
      pendingOrders: getOrdersCountByStatus(orders, OrderStatus.pending),
      preparingOrders: getOrdersCountByStatus(orders, OrderStatus.preparing),
      assignedOrders: getOrdersCountByStatus(orders, OrderStatus.assigned),
      onTheWayOrders: getOrdersCountByStatus(orders, OrderStatus.onTheWay),
      deliveredOrders: getOrdersCountByStatus(orders, OrderStatus.delivered),
      cancelledOrders: getOrdersCountByStatus(orders, OrderStatus.cancelled),
    );
  }
}

/// Data class to hold order statistics
class OrderStatistics {
  final int totalOrders;
  final double totalRevenue;
  final double averageOrderValue;
  final int pendingOrders;
  final int preparingOrders;
  final int assignedOrders;
  final int onTheWayOrders;
  final int deliveredOrders;
  final int cancelledOrders;

  OrderStatistics({
    required this.totalOrders,
    required this.totalRevenue,
    required this.averageOrderValue,
    required this.pendingOrders,
    required this.preparingOrders,
    required this.assignedOrders,
    required this.onTheWayOrders,
    required this.deliveredOrders,
    required this.cancelledOrders,
  });

  @override
  String toString() {
    return '''OrderStatistics(
      total: $totalOrders,
      revenue: \$$totalRevenue,
      avg: \$$averageOrderValue,
      pending: $pendingOrders,
      preparing: $preparingOrders,
      assigned: $assignedOrders,
      onTheWay: $onTheWayOrders,
      delivered: $deliveredOrders,
      cancelled: $cancelledOrders
    )''';
  }
}
