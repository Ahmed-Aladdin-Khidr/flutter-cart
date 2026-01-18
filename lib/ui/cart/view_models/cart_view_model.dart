import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_files/domain/models/cart_item.dart';
import 'package:riverpod_files/domain/models/product.dart';
import 'package:riverpod_files/data/repositories/cart_repository.dart';
import 'package:riverpod_files/config/providers.dart';
import 'package:riverpod_files/ui/home/view_models/home_view_model.dart';

part 'cart_view_model.g.dart';

class CartState {
  final List<CartItem> cartItems;
  final double total;
  final int itemCount;
  final bool isLoading;

  CartState({
    this.cartItems = const [],
    this.total = 0.0,
    this.itemCount = 0,
    this.isLoading = false,
  });

  CartState copyWith({
    List<CartItem>? cartItems,
    double? total,
    int? itemCount,
    bool? isLoading,
  }) {
    return CartState(
      cartItems: cartItems ?? this.cartItems,
      total: total ?? this.total,
      itemCount: itemCount ?? this.itemCount,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

@Riverpod(keepAlive: true)
class CartViewModel extends _$CartViewModel {
  @override
  CartState build() {
    // Load cart data asynchronously
    Future.microtask(() => loadCart());
    return CartState(isLoading: true);
  }

  Future<CartRepository> get _cartRepository async {
    return await ref.read(cartRepositoryProvider.future);
  }

  Future<void> loadCart() async {
    state = state.copyWith(isLoading: true);
    
    final cartRepo = await _cartRepository;
    final cartItems = await cartRepo.getCartItems();
    final total = await cartRepo.getCartTotal();
    final itemCount = await cartRepo.getCartItemCount();

    state = CartState(
      cartItems: cartItems,
      total: total,
      itemCount: itemCount,
      isLoading: false,
    );
  }

  Future<void> updateQuantity(Product product, int quantity) async {
    final cartRepo = await _cartRepository;
    await cartRepo.updateQuantity(product, quantity);
    await loadCart();
    // Notify home screen to update
    ref.invalidate(homeViewModelProvider);
  }

  Future<void> incrementQuantity(Product product) async {
    final cartRepo = await _cartRepository;
    final currentQuantity = await cartRepo.getProductQuantity(product);
    await updateQuantity(product, currentQuantity + 1);
  }

  Future<void> decrementQuantity(Product product) async {
    final cartRepo = await _cartRepository;
    final currentQuantity = await cartRepo.getProductQuantity(product);
    if (currentQuantity > 1) {
      await updateQuantity(product, currentQuantity - 1);
    }
  }

  Future<void> removeFromCart(Product product) async {
    final cartRepo = await _cartRepository;
    await cartRepo.removeFromCart(product);
    await loadCart();
    // Notify home screen to update
    ref.invalidate(homeViewModelProvider);
  }

  Future<void> clearCart() async {
    final cartRepo = await _cartRepository;
    await cartRepo.clearCart();
    await loadCart();
    // Notify home screen to update - important!
    ref.invalidate(homeViewModelProvider);
  }
}
