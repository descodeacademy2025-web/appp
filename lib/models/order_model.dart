import 'sandwich_model.dart';
import 'location_model.dart';
import 'addon_model.dart';

/// Order status enum
enum OrderStatus {
  pending,
  preparing,
  assigned,
  onTheWay,
  delivered,
  cancelled,
}

/// Cart item model with JSON serialization
class CartItem {
  final Sandwich sandwich;
  final int quantity;

  CartItem({
    required this.sandwich,
    required this.quantity,
  }) : assert(quantity > 0, 'Quantity must be greater than 0');

  double get totalPrice => sandwich.price * quantity;

  /// Convert CartItem to JSON
  /// Returns a Map representation of the CartItem object
  Map<String, dynamic> toJson() {
    return {
      'sandwich': sandwich.toJson(),
      'quantity': quantity,
    };
  }

  /// Create CartItem from JSON
  /// Throws FormatException if JSON is invalid
  factory CartItem.fromJson(Map<String, dynamic> json) {
    try {
      return CartItem(
        sandwich: Sandwich.fromJson(json['sandwich'] as Map<String, dynamic>),
        quantity: _parseInt(json['quantity'], 1),
      );
    } catch (e) {
      throw FormatException('Failed to parse CartItem from JSON: $e', json);
    }
  }

  /// Helper method to safely parse int from JSON
  static int _parseInt(dynamic value, int defaultValue) {
    if (value == null) return defaultValue;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? defaultValue;
    }
    return defaultValue;
  }

  CartItem copyWith({
    Sandwich? sandwich,
    int? quantity,
  }) {
    return CartItem(
      sandwich: sandwich ?? this.sandwich,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  String toString() {
    return 'CartItem(sandwich: ${sandwich.name}, quantity: $quantity, total: \$$totalPrice)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CartItem &&
        other.sandwich.id == sandwich.id &&
        other.quantity == quantity;
  }

  @override
  int get hashCode => Object.hash(sandwich.id, quantity);
}

/// Order model with JSON serialization
class Order {
  final String id;
  final String customerId;
  final String customerName;
  final String customerPhone;
  final List<CartItem> items;
  final List<OrderAddOn> addOns; // الإضافات
  final double itemsTotal;
  final double addOnsTotal;
  final double deliveryFee;
  final double totalPrice;
  final AppLocation deliveryLocation;
  final String customerAddress; // العنوان الكامل من المستخدم
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? deliveryUserId;
  final String? deliveryUserName;
  final String? notes;

  Order({
    required this.id,
    required this.customerId,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    this.addOns = const [],
    required this.itemsTotal,
    double? addOnsTotal,
    required this.deliveryFee,
    required this.totalPrice,
    required this.deliveryLocation,
    required this.customerAddress,
    this.status = OrderStatus.pending,
    required this.createdAt,
    this.updatedAt,
    this.deliveryUserId,
    this.deliveryUserName,
    this.notes,
  }) : addOnsTotal = addOnsTotal ?? _calculateAddOnsTotal(addOns),
       assert(items.isNotEmpty, 'Order must have at least one item');

  /// Calculate total add-ons price
  static double _calculateAddOnsTotal(List<OrderAddOn> addOns) {
    return addOns.fold<double>(0.0, (sum, addon) => sum + addon.totalPrice);
  }

  /// Convert Order to JSON
  /// Returns a Map representation of the Order object
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerId': customerId,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'items': items.map((item) => item.toJson()).toList(),
      'addOns': addOns.map((addon) => addon.toJson()).toList(),
      'itemsTotal': itemsTotal,
      'addOnsTotal': addOnsTotal,
      'deliveryFee': deliveryFee,
      'totalPrice': totalPrice,
      'deliveryLocation': deliveryLocation.toJson(),
      'customerAddress': customerAddress,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
      if (deliveryUserId != null) 'deliveryUserId': deliveryUserId,
      if (deliveryUserName != null) 'deliveryUserName': deliveryUserName,
      if (notes != null) 'notes': notes,
    };
  }

  /// Create Order from JSON
  /// Throws FormatException if JSON is invalid
  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      final items = _parseCartItems(json['items']);
      final addOns = _parseOrderAddOns(json['addOns']);
      final itemsTotal = _parseDouble(json['itemsTotal'], _calculateItemsTotal(items));
      final addOnsTotal = _parseDouble(json['addOnsTotal'], _calculateAddOnsTotal(addOns));
      final deliveryFee = _parseDouble(json['deliveryFee'], 0.0);
      final totalPrice = _parseDouble(json['totalPrice'], itemsTotal + addOnsTotal + deliveryFee);
      
      return Order(
        id: json['id'] as String? ?? '',
        customerId: json['customerId'] as String? ?? '',
        customerName: json['customerName'] as String? ?? '',
        customerPhone: json['customerPhone'] as String? ?? '',
        items: items,
        addOns: addOns,
        itemsTotal: itemsTotal,
        addOnsTotal: addOnsTotal,
        deliveryFee: deliveryFee,
        totalPrice: totalPrice,
        deliveryLocation: AppLocation.fromJson(
          json['deliveryLocation'] as Map<String, dynamic>,
        ),
        customerAddress: json['customerAddress'] as String? ?? '',
        status: _parseOrderStatus(json['status']),
        createdAt: _parseDateTime(json['createdAt']),
        updatedAt: json['updatedAt'] != null
            ? _parseDateTime(json['updatedAt'])
            : null,
        deliveryUserId: json['deliveryUserId'] as String?,
        deliveryUserName: json['deliveryUserName'] as String?,
        notes: json['notes'] as String?,
      );
    } catch (e) {
      throw FormatException('Failed to parse Order from JSON: $e', json);
    }
  }

  /// Calculate items total
  static double _calculateItemsTotal(List<CartItem> items) {
    return items.fold<double>(0.0, (sum, item) => sum + item.totalPrice);
  }

  /// Helper method to parse OrderAddOn list from JSON
  static List<OrderAddOn> _parseOrderAddOns(dynamic addOnsValue) {
    if (addOnsValue == null || addOnsValue is! List) {
      return [];
    }
    return addOnsValue
        .map((addon) => OrderAddOn.fromJson(addon as Map<String, dynamic>))
        .toList();
  }

  /// Helper method to parse CartItem list from JSON
  static List<CartItem> _parseCartItems(dynamic itemsValue) {
    if (itemsValue == null || itemsValue is! List) {
      return [];
    }
    return itemsValue
        .map((item) => CartItem.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// Helper method to parse OrderStatus from string
  static OrderStatus _parseOrderStatus(dynamic statusValue) {
    if (statusValue == null) return OrderStatus.pending;
    
    final statusString = statusValue.toString().toLowerCase();
    return OrderStatus.values.firstWhere(
      (e) => e.name.toLowerCase() == statusString,
      orElse: () => OrderStatus.pending,
    );
  }

  /// Helper method to safely parse double from JSON
  static double _parseDouble(dynamic value, double defaultValue) {
    if (value == null) return defaultValue;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? defaultValue;
    }
    return defaultValue;
  }

  /// Helper method to parse DateTime from JSON
  static DateTime _parseDateTime(dynamic dateValue) {
    if (dateValue == null) {
      throw FormatException('DateTime value cannot be null');
    }
    if (dateValue is DateTime) return dateValue;
    if (dateValue is String) {
      return DateTime.parse(dateValue);
    }
    throw FormatException('Invalid DateTime format: $dateValue');
  }

  /// Create a copy of Order with updated fields
  Order copyWith({
    String? id,
    String? customerId,
    String? customerName,
    String? customerPhone,
    List<CartItem>? items,
    List<OrderAddOn>? addOns,
    double? itemsTotal,
    double? addOnsTotal,
    double? deliveryFee,
    double? totalPrice,
    AppLocation? deliveryLocation,
    String? customerAddress,
    OrderStatus? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? deliveryUserId,
    String? deliveryUserName,
    String? notes,
  }) {
    return Order(
      id: id ?? this.id,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      items: items ?? this.items,
      addOns: addOns ?? this.addOns,
      itemsTotal: itemsTotal ?? this.itemsTotal,
      addOnsTotal: addOnsTotal ?? this.addOnsTotal,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      totalPrice: totalPrice ?? this.totalPrice,
      deliveryLocation: deliveryLocation ?? this.deliveryLocation,
      customerAddress: customerAddress ?? this.customerAddress,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deliveryUserId: deliveryUserId ?? this.deliveryUserId,
      deliveryUserName: deliveryUserName ?? this.deliveryUserName,
      notes: notes ?? this.notes,
    );
  }

  @override
  String toString() {
    return 'Order(id: $id, customer: $customerName, status: $status, total: \$$totalPrice, addOns: ${addOns.length}, fee: \$$deliveryFee)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
