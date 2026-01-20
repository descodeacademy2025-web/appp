/// Location model for storing GPS coordinates with JSON serialization
class AppLocation {
  final double latitude;
  final double longitude;
  final String? address;

  AppLocation({
    required this.latitude,
    required this.longitude,
    this.address,
  });

  /// Convert Location to JSON
  /// Returns a Map representation of the AppLocation object
  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      if (address != null) 'address': address,
    };
  }

  /// Create Location from JSON
  /// Throws FormatException if JSON is invalid
  factory AppLocation.fromJson(Map<String, dynamic> json) {
    try {
      return AppLocation(
        latitude: _parseDouble(json['latitude'], 0.0),
        longitude: _parseDouble(json['longitude'], 0.0),
        address: json['address'] as String?,
      );
    } catch (e) {
      throw FormatException('Failed to parse AppLocation from JSON: $e', json);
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

  /// Create a copy of Location with updated fields
  AppLocation copyWith({
    double? latitude,
    double? longitude,
    String? address,
  }) {
    return AppLocation(
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      address: address ?? this.address,
    );
  }

  @override
  String toString() {
    return 'AppLocation(lat: $latitude, lng: $longitude, address: $address)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AppLocation &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(latitude, longitude);
}
