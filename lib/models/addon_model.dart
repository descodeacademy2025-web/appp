/// Add-on model for sandwich extras
class AddOn {
  final String id;
  final String name;
  final String description;
  final double price;
  final bool isAvailable;

  AddOn({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.isAvailable = true,
  });

  /// Convert AddOn to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'isAvailable': isAvailable,
    };
  }

  /// Create AddOn from JSON
  factory AddOn.fromJson(Map<String, dynamic> json) {
    return AddOn(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }

  @override
  String toString() => 'AddOn(id: $id, name: $name, price: $price)';
}

/// Model for selected add-ons in an order
class OrderAddOn {
  final String addOnId;
  final String name;
  final double price;
  final int quantity;

  OrderAddOn({
    required this.addOnId,
    required this.name,
    required this.price,
    this.quantity = 1,
  });

  /// Total price for this add-on
  double get totalPrice => price * quantity;

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'addOnId': addOnId,
      'name': name,
      'price': price,
      'quantity': quantity,
    };
  }

  /// Create from JSON
  factory OrderAddOn.fromJson(Map<String, dynamic> json) {
    return OrderAddOn(
      addOnId: json['addOnId'] as String? ?? '',
      name: json['name'] as String? ?? '',
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      quantity: json['quantity'] as int? ?? 1,
    );
  }

  @override
  String toString() => 'OrderAddOn(name: $name, quantity: $quantity, price: $totalPrice)';
}
