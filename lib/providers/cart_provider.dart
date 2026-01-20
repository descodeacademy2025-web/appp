import 'package:flutter/foundation.dart';
import '../models/order_model.dart';

/// Provider for shopping cart state management
class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => _items;
  int get itemCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice =>
      _items.fold(0.0, (sum, item) => sum + item.totalPrice);
  bool get isEmpty => _items.isEmpty;

  /// Add item to cart
  void addItem(CartItem item) {
    final index = _items.indexWhere(
      (i) => i.sandwich.id == item.sandwich.id,
    );

    if (index >= 0) {
      _items[index] = _items[index].copyWith(
        quantity: _items[index].quantity + item.quantity,
      );
    } else {
      _items.add(item);
    }

    notifyListeners();
  }

  /// Remove item from cart
  void removeItem(String sandwichId) {
    _items.removeWhere((item) => item.sandwich.id == sandwichId);
    notifyListeners();
  }

  /// Update item quantity
  void updateQuantity(String sandwichId, int quantity) {
    if (quantity <= 0) {
      removeItem(sandwichId);
      return;
    }

    final index = _items.indexWhere((item) => item.sandwich.id == sandwichId);
    if (index >= 0) {
      _items[index] = _items[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  /// Clear cart
  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}

