
import '../models/user_model.dart';
import 'json_storage_service.dart';

/// Service for handling authentication
class AuthService {
  static const String _usersKey = 'users';
  static const String _currentUserKey = 'current_user';
  static const String _rememberMeKey = 'remember_me_credentials';

  Future<void> saveRememberMeCredentials({
    required String email,
    required String password,
  }) async {
    print('DEBUG: Attempting to save Remember Me credentials for $email');
    final result = await JsonStorageService.writeJson(
      key: _rememberMeKey,
      data: {
        'email': email,
        'password': password,
      },
    );
    print('DEBUG: Save Remember Me result: $result');
  }

  Future<Map<String, String>?> getRememberMeCredentials() async {
    print('DEBUG: Attempting to retrieve Remember Me credentials');
    final data = await JsonStorageService.readJson(key: _rememberMeKey);
    print('DEBUG: Retrieved data: $data');
    if (data != null && data is Map<String, dynamic>) {
      return {
        'email': data['email'] as String? ?? '',
        'password': data['password'] as String? ?? '',
      };
    }
    return null;
  }

  Future<void> clearRememberMeCredentials() async {
    await JsonStorageService.delete(key: _rememberMeKey);
  }

  /// Initialize default users (for demo purposes)
  Future<void> initializeDefaultUsers() async {
    final usersJson = await JsonStorageService.readJson(key: _usersKey);
    
    if (usersJson == null || (usersJson is List && usersJson.isEmpty)) {
      // Create default users
      final defaultUsers = [
        User(
          id: 'admin1',
          name: 'Admin User',
          email: 'admin@admin.com',
          phone: '+1234567890',
          role: UserRole.admin,
          password: 'admin123',
        ),
        User(
          id: 'delivery1',
          name: 'Delivery User',
          email: 'delivery@delivery.com',
          phone: '+1234567891',
          role: UserRole.delivery,
          password: 'delivery123',
        ),
      ];

      await saveUsers(defaultUsers);
      print('Initialized default users');
    } else {
      print('Users already exist in storage');
      final users = await getUsers();
      print('Existing users: ${users.map((u) => '${u.email} (${u.role.name})').toList()}');
    }
  }

  /// Get all users
  Future<List<User>> getUsers() async {
    return await JsonStorageService.readJsonListAs<User>(
      key: _usersKey,
      parser: (json) => User.fromJson(json),
    );
  }

  /// Save users to storage
  Future<void> saveUsers(List<User> users) async {
    await JsonStorageService.writeJsonList<User>(
      key: _usersKey,
      items: users,
      toJson: (user) => user.toJson(),
    );
  }

  /// Login user (for admin and delivery)
  Future<User?> login(String email, String password) async {
    final users = await getUsers();
    print('Login attempt - Email: $email, Password: $password');
    print('Available users: ${users.map((u) => '${u.email}/${u.password} (${u.role.name})').toList()}');
    
    final user = users.firstWhere(
      (u) => u.email == email && u.password == password,
      orElse: () => User(
        id: '',
        name: '',
        email: '',
        phone: '',
        role: UserRole.customer,
      ),
    );

    if (user.id.isEmpty) {
      print('Login failed: User not found or password mismatch');
      return null;
    }

    print('Login successful for user: ${user.email}');
    await setCurrentUser(user);
    return user;
  }

  /// Create customer user (no password required)
  Future<User> createCustomer({
    required String name,
    required String email,
    required String phone,
  }) async {
    final users = await getUsers();
    final customer = User(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      email: email,
      phone: phone,
      role: UserRole.customer,
    );

    users.add(customer);
    await saveUsers(users);
    await setCurrentUser(customer);
    return customer;
  }

  /// Get current logged in user
  Future<User?> getCurrentUser() async {
    final userJson = await JsonStorageService.readJsonAs<User>(
      key: _currentUserKey,
      parser: (json) => User.fromJson(json),
    );
    return userJson;
  }

  /// Set current user
  Future<void> setCurrentUser(User user) async {
    await JsonStorageService.writeJson(
      key: _currentUserKey,
      data: user.toJson(),
    );
  }

  /// Logout current user
  Future<void> logout() async {
    await JsonStorageService.delete(key: _currentUserKey);
  }
  /// Reset all data and reinitialize (for debugging)
  Future<void> resetAndReinitialize() async {
    print('Resetting all user data...');
    await JsonStorageService.delete(key: _usersKey);
    await JsonStorageService.delete(key: _currentUserKey);
    await initializeDefaultUsers();
    print('Data reset and reinitialized');
  }
  /// Get delivery users
  Future<List<User>> getDeliveryUsers() async {
    final users = await getUsers();
    return users.where((user) => user.role == UserRole.delivery).toList();
  }

  /// Create delivery user (for admin)
  Future<bool> createDeliveryUser({
    required String name,
    required String email,
    required String password,
    required String phone,
  }) async {
    try {
      final users = await getUsers();
      
      // Check if email already exists
      final emailExists = users.any((u) => u.email == email);
      if (emailExists) {
        print('Email already exists: $email');
        return false;
      }

      final deliveryUser = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        email: email,
        phone: phone,
        role: UserRole.delivery,
        password: password,
        isActive: true,
        createdAt: DateTime.now(),
      );

      users.add(deliveryUser);
      await saveUsers(users);
      print('Created delivery user: ${deliveryUser.email}');
      return true;
    } catch (e) {
      print('Failed to create delivery user: $e');
      return false;
    }
  }

  /// Enable/Disable delivery user
  Future<bool> setDeliveryUserActive(String deliveryUserId, bool isActive) async {
    try {
      final users = await getUsers();
      final index = users.indexWhere((u) => u.id == deliveryUserId && u.role == UserRole.delivery);
      
      if (index == -1) {
        print('Delivery user not found: $deliveryUserId');
        return false;
      }

      users[index] = users[index].copyWith(isActive: isActive);
      await saveUsers(users);
      print('Set delivery user ${isActive ? 'active' : 'inactive'}: $deliveryUserId');
      return true;
    } catch (e) {
      print('Failed to update delivery user status: $e');
      return false;
    }
  }

  /// Delete delivery user
  Future<bool> deleteDeliveryUser(String deliveryUserId) async {
    try {
      final users = await getUsers();
      final initialLength = users.length;
      
      users.removeWhere((u) => u.id == deliveryUserId && u.role == UserRole.delivery);
      
      if (users.length == initialLength) {
        print('Delivery user not found: $deliveryUserId');
        return false;
      }

      await saveUsers(users);
      print('Deleted delivery user: $deliveryUserId');
      return true;
    } catch (e) {
      print('Failed to delete delivery user: $e');
      return false;
    }
  }
}
