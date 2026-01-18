import 'package:riverpod_files/data/services/cart_service.dart';
import 'package:riverpod_files/data/repositories/products_repository.dart';
import 'package:riverpod_files/domain/models/cart_item.dart';
import 'package:riverpod_files/domain/models/product.dart';

/// Repository that transforms raw cart data from CartService into domain models
class CartRepository {
  final CartService _cartService;
  final ProductsRepository _productsRepository;

  CartRepository({
    required CartService cartService,
    required ProductsRepository productsRepository,
  })  : _cartService = cartService,
        _productsRepository = productsRepository;

  /// Get all cart items with full product data
  Future<List<CartItem>> getCartItems() async {
    final cartData = await _cartService.getCartData();
    final List<CartItem> cartItems = [];

    for (var entry in cartData.entries) {
      try {
        // Fetch product from repository to get full product data
        final product = await _productsRepository.getProductById(entry.key);
        cartItems.add(CartItem(
          product: product,
          quantity: entry.value,
        ));
      } catch (e) {
        // If product not found, skip it
        continue;
      }
    }

    return cartItems;
  }

  /// Add product to cart (increment quantity by 1)
  Future<void> addToCart(Product product) async {
    await _cartService.addProduct(product.id, 1);
  }

  /// Remove product from cart completely
  Future<void> removeFromCart(Product product) async {
    await _cartService.removeProduct(product.id);
  }

  /// Update quantity of a product in cart
  Future<void> updateQuantity(Product product, int quantity) async {
    await _cartService.updateQuantity(product.id, quantity);
  }

  /// Clear all items from cart
  Future<void> clearCart() async {
    await _cartService.clearCart();
  }

  /// Get total number of items in cart
  Future<int> getCartItemCount() async {
    final cartData = await _cartService.getCartData();
    int total = 0;
    for (var quantity in cartData.values) {
      total += quantity;
    }
    return total;
  }

  /// Get total price of all items in cart
  Future<double> getCartTotal() async {
    final cartItems = await getCartItems();
    double total = 0.0;
    for (var item in cartItems) {
      total += item.totalPrice;
    }
    return total;
  }

  /// Check if product is in cart
  Future<bool> isInCart(Product product) async {
    final cartData = await _cartService.getCartData();
    return cartData.containsKey(product.id);
  }

  /// Get quantity of a specific product
  Future<int> getProductQuantity(Product product) async {
    final cartData = await _cartService.getCartData();
    return cartData[product.id] ?? 0;
  }
}
