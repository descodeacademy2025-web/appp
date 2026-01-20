/// User model representing different roles in the application
enum UserRole {
  customer,
  admin,
  delivery,
}

/// User model with JSON serialization
class User {
  final String id;
  final String name;
  final String email;
  final String phone;
  final UserRole role;
  final String? password; // Only for admin/delivery login
  final bool? isActive; // For delivery users (enable/disable)
  final DateTime? createdAt; // Account creation date

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.password,
    this.isActive,
    this.createdAt,
  });

  /// Convert User to JSON
  /// Returns a Map representation of the User object
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'role': role.name,
      if (password != null) 'password': password,
      if (isActive != null) 'isActive': isActive,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  /// Create User from JSON
  /// Throws FormatException if JSON is invalid
  factory User.fromJson(Map<String, dynamic> json) {
    try {
      return User(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        role: _parseUserRole(json['role']),
        password: json['password'] as String?,
        isActive: json['isActive'] as bool?,
        createdAt: json['createdAt'] != null
            ? DateTime.parse(json['createdAt'] as String)
            : null,
      );
    } catch (e) {
      throw FormatException('Failed to parse User from JSON: $e', json);
    }
  }

  /// Helper method to parse UserRole from string
  static UserRole _parseUserRole(dynamic roleValue) {
    if (roleValue == null) return UserRole.customer;
    
    final roleString = roleValue.toString().toLowerCase();
    return UserRole.values.firstWhere(
      (e) => e.name.toLowerCase() == roleString,
      orElse: () => UserRole.customer,
    );
  }

  /// Create a copy of User with updated fields
  User copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    UserRole? role,
    String? password,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      role: role ?? this.role,
      password: password ?? this.password,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, email: $email, role: $role)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User &&
        other.id == id &&
        other.email == email &&
        other.role == role;
  }

  @override
  int get hashCode => Object.hash(id, email, role);
}
