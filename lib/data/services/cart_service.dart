import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Service for persisting cart data to local storage
class CartService {
  static const String _cartKey = 'shopping_cart';
  final SharedPreferences _prefs;

  CartService({required SharedPreferences prefs}) : _prefs = prefs;

  /// Get cart data from local storage
  /// Returns Map<productId, quantity>
  Future<Map<int, int>> getCartData() async {
    final cartJson = _prefs.getString(_cartKey);
    if (cartJson == null || cartJson.isEmpty) {
      return {};
    }

    try {
      final Map<String, dynamic> decoded = jsonDecode(cartJson);
      // Convert String keys to int keys
      return decoded.map((key, value) => MapEntry(int.parse(key), value as int));
    } catch (e) {
      // If parsing fails, return empty cart
      return {};
    }
  }

  /// Save cart data to local storage
  /// Expects Map<productId, quantity>
  Future<void> saveCartData(Map<int, int> cartData) async {
    // Convert int keys to String keys for JSON
    final Map<String, dynamic> toSave =
        cartData.map((key, value) => MapEntry(key.toString(), value));
    
    final cartJson = jsonEncode(toSave);
    await _prefs.setString(_cartKey, cartJson);
  }

  /// Clear all cart data
  Future<void> clearCart() async {
    await _prefs.remove(_cartKey);
  }

  /// Add or update a product in cart
  Future<void> addProduct(int productId, int quantity) async {
    final cartData = await getCartData();
    cartData[productId] = (cartData[productId] ?? 0) + quantity;
    await saveCartData(cartData);
  }

  /// Remove a product from cart
  Future<void> removeProduct(int productId) async {
    final cartData = await getCartData();
    cartData.remove(productId);
    await saveCartData(cartData);
  }

  /// Update product quantity
  Future<void> updateQuantity(int productId, int quantity) async {
    final cartData = await getCartData();
    if (quantity <= 0) {
      cartData.remove(productId);
    } else {
      cartData[productId] = quantity;
    }
    await saveCartData(cartData);
  }
}
