import 'package:riverpod_files/core/constants/api_constants.dart';
import 'package:riverpod_files/data/model/product_dto.dart';
import 'package:riverpod_files/data/services/products_api_service.dart';
import 'package:riverpod_files/domain/models/product.dart';

class ProductsRepository {
  final ProductsApiService _apiService;
  final Map<int, Product> _cache = {};
  List<Product>? _allProductsCache;

  ProductsRepository({required ProductsApiService apiService})
      : _apiService = apiService;

  /// Fetch products with pagination
  Future<List<Product>> getProducts({
    int limit = ApiConstants.defaultLimit,
    int skip = ApiConstants.defaultSkip,
  }) async {
    // Return cached products if available and requesting from the beginning
    if (skip == 0 && _allProductsCache != null && _allProductsCache!.length >= limit) {
      return _allProductsCache!.take(limit).toList();
    }

    final response = await _apiService.fetchProducts(limit: limit, skip: skip);
    final products = response.products.map(_mapToDomain).toList();

    // Cache products
    for (var product in products) {
      _cache[product.id] = product;
    }

    // Cache all products if fetching from beginning
    if (skip == 0) {
      _allProductsCache = products;
    }

    return products;
  }

  /// Fetch a single product by ID
  Future<Product> getProductById(int id) async {
    // Return from cache if available
    if (_cache.containsKey(id)) {
      return _cache[id]!;
    }

    final productDto = await _apiService.fetchProductById(id);
    final product = _mapToDomain(productDto);

    // Cache the product
    _cache[id] = product;

    return product;
  }

  /// Search products by query
  Future<List<Product>> searchProducts({
    required String query,
    int limit = ApiConstants.defaultLimit,
    int skip = ApiConstants.defaultSkip,
  }) async {
    if (query.isEmpty) {
      return [];
    }

    final response = await _apiService.searchProducts(
      query: query,
      limit: limit,
      skip: skip,
    );

    final products = response.products.map(_mapToDomain).toList();

    // Cache products
    for (var product in products) {
      _cache[product.id] = product;
    }

    return products;
  }

  /// Clear cached products
  void clearCache() {
    _cache.clear();
    _allProductsCache = null;
  }

  /// Map DTO to domain model
  Product _mapToDomain(ProductDto dto) {
    return Product(
      id: dto.id,
      title: dto.title,
      description: dto.description,
      category: dto.category,
      price: dto.price,
      discountPercentage: dto.discountPercentage,
      rating: dto.rating,
      stock: dto.stock,
      tags: dto.tags,
      brand: dto.brand,
      thumbnail: dto.thumbnail,
      images: dto.images,
      availabilityStatus: dto.availabilityStatus,
    );
  }
}
