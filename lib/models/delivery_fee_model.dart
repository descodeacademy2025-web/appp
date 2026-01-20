/// Delivery fee configuration model
class DeliveryFee {
  final String id;
  final double baseFee; // رسم التوصيل الأساسي
  final double minOrderAmount; // الحد الأدنى للطلب
  final double freeDeliveryAbove; // توصيل مجاني فوق هذا المبلغ
  final bool isActive;
  final DateTime lastUpdated;

  DeliveryFee({
    required this.id,
    required this.baseFee,
    this.minOrderAmount = 0.0,
    this.freeDeliveryAbove = 0.0,
    this.isActive = true,
    DateTime? lastUpdated,
  }) : lastUpdated = lastUpdated ?? DateTime.now();

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'baseFee': baseFee,
      'minOrderAmount': minOrderAmount,
      'freeDeliveryAbove': freeDeliveryAbove,
      'isActive': isActive,
      'lastUpdated': lastUpdated.toIso8601String(),
    };
  }

  /// Create from JSON
  factory DeliveryFee.fromJson(Map<String, dynamic> json) {
    return DeliveryFee(
      id: json['id'] as String? ?? 'default',
      baseFee: (json['baseFee'] as num?)?.toDouble() ?? 0.0,
      minOrderAmount: (json['minOrderAmount'] as num?)?.toDouble() ?? 0.0,
      freeDeliveryAbove: (json['freeDeliveryAbove'] as num?)?.toDouble() ?? 0.0,
      isActive: json['isActive'] as bool? ?? true,
      lastUpdated: json['lastUpdated'] != null
          ? DateTime.parse(json['lastUpdated'] as String)
          : DateTime.now(),
    );
  }

  /// Calculate delivery fee based on order total
  double calculateFee(double orderTotal) {
    if (!isActive) return 0.0;
    if (freeDeliveryAbove > 0 && orderTotal >= freeDeliveryAbove) return 0.0;
    if (orderTotal < minOrderAmount) return baseFee; // Still charge even if below minimum
    return baseFee;
  }

  @override
  String toString() => 'DeliveryFee(baseFee: $baseFee, freeAbove: $freeDeliveryAbove)';
}
