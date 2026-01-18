import 'package:flutter/material.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:riverpod_files/domain/models/product.dart';
import 'package:riverpod_files/data/repositories/cart_repository.dart';
import 'package:riverpod_files/data/repositories/products_repository.dart';
import 'package:riverpod_files/config/providers.dart';
import 'package:riverpod_files/ui/cart/view_models/cart_view_model.dart';

part 'home_view_model.g.dart';

class HomeState {
  final List<Product> products;
  final bool isLoading;
  final String? error;
  final String searchQuery;
  final bool isSearching;
  final Set<int> productsInCart; // Track which products are in cart

  HomeState({
    this.products = const [],
    this.isLoading = false,
    this.error,
    this.searchQuery = '',
    this.isSearching = false,
    this.productsInCart = const {},
  });

  HomeState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
    String? searchQuery,
    bool? isSearching,
    Set<int>? productsInCart,
  }) {
    return HomeState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      searchQuery: searchQuery ?? this.searchQuery,
      isSearching: isSearching ?? this.isSearching,
      productsInCart: productsInCart ?? this.productsInCart,
    );
  }
}

@Riverpod(keepAlive: true)
class HomeViewModel extends _$HomeViewModel {
  ProductsRepository get _productsRepository => ref.read(productsRepositoryProvider);

  @override
  HomeState build() {
    // Load products and cart status asynchronously
    Future.microtask(() async {
      await loadProducts();
      await _refreshCartStatus();
    });
    
    return HomeState();
  }

  Future<CartRepository> get _cartRepository async {
    return await ref.read(cartRepositoryProvider.future);
  }

  Future<void> loadProducts() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final products = await _productsRepository.getProducts();
      state = state.copyWith(
        products: products,
        isLoading: false,
      );
      await _refreshCartStatus();
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      debugPrint('Error loading products: $e');
    }
  }

  Future<void> searchProducts(String query) async {
    state = state.copyWith(
      searchQuery: query,
      isSearching: true,
      error: null,
    );

    try {
      if (query.isEmpty) {
        await loadProducts();
        state = state.copyWith(isSearching: false);
      } else {
        final products = await _productsRepository.searchProducts(query: query);
        state = state.copyWith(
          products: products,
          isSearching: false,
        );
        await _refreshCartStatus();
      }
    } catch (e) {
      state = state.copyWith(
        isSearching: false,
        error: e.toString(),
      );
      debugPrint('Error searching products: $e');
    }
  }

  Future<void> addToCart(Product product) async {
    final cartRepo = await _cartRepository;
    await cartRepo.addToCart(product);
    await _refreshCartStatus();
    // Notify cart screen to refresh
    ref.invalidate(cartViewModelProvider);
  }

  Future<void> removeFromCart(Product product) async {
    final cartRepo = await _cartRepository;
    await cartRepo.removeFromCart(product);
    await _refreshCartStatus();
    // Notify cart screen to refresh
    ref.invalidate(cartViewModelProvider);
  }

  bool isInCart(Product product) {
    return state.productsInCart.contains(product.id);
  }

  Future<void> _refreshCartStatus() async {
    final cartRepo = await _cartRepository;
    final Set<int> inCart = {};
    for (var product in state.products) {
      if (await cartRepo.isInCart(product)) {
        inCart.add(product.id);
      }
    }
    state = state.copyWith(productsInCart: inCart);
  }

  void refresh() {
    loadProducts();
  }
}
