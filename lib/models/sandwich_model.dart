/// Sandwich model representing menu items with JSON serialization
class Sandwich {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final bool isAvailable;

  Sandwich({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    this.isAvailable = true,
  });

  /// Convert Sandwich to JSON
  /// Returns a Map representation of the Sandwich object
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'imageUrl': imageUrl,
      'isAvailable': isAvailable,
    };
  }

  /// Create Sandwich from JSON
  /// Throws FormatException if JSON is invalid
  factory Sandwich.fromJson(Map<String, dynamic> json) {
    try {
      return Sandwich(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        description: json['description'] as String? ?? '',
        price: _parseDouble(json['price'], 0.0),
        imageUrl: json['imageUrl'] as String? ?? '',
        isAvailable: json['isAvailable'] as bool? ?? true,
      );
    } catch (e) {
      throw FormatException('Failed to parse Sandwich from JSON: $e', json);
    }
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

  /// Create a copy of Sandwich with updated fields
  Sandwich copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? imageUrl,
    bool? isAvailable,
  }) {
    return Sandwich(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      imageUrl: imageUrl ?? this.imageUrl,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  @override
  String toString() {
    return 'Sandwich(id: $id, name: $name, price: \$$price, available: $isAvailable)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Sandwich &&
        other.id == id &&
        other.name == name &&
        other.price == price;
  }

  @override
  int get hashCode => Object.hash(id, name, price);
}
