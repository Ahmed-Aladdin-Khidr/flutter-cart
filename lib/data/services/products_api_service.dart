import 'package:riverpod_files/core/network/api_client.dart';
import 'package:riverpod_files/core/constants/api_constants.dart';
import 'package:riverpod_files/data/model/product_dto.dart';
import 'package:riverpod_files/data/model/products_response_dto.dart';

class ProductsApiService {
  final ApiClient _apiClient;

  ProductsApiService({required ApiClient apiClient}) : _apiClient = apiClient;

  /// Fetch products with pagination
  Future<ProductsResponseDto> fetchProducts({
    int limit = ApiConstants.defaultLimit,
    int skip = ApiConstants.defaultSkip,
  }) async {
    final response = await _apiClient.get(
      ApiConstants.productsEndpoint,
      queryParameters: {
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    return ProductsResponseDto.fromJson(response);
  }

  /// Fetch a single product by ID
  Future<ProductDto> fetchProductById(int id) async {
    final response = await _apiClient.get('${ApiConstants.productsEndpoint}/$id');
    return ProductDto.fromJson(response);
  }

  /// Search products by query
  Future<ProductsResponseDto> searchProducts({
    required String query,
    int limit = ApiConstants.defaultLimit,
    int skip = ApiConstants.defaultSkip,
  }) async {
    final response = await _apiClient.get(
      ApiConstants.searchProductsEndpoint,
      queryParameters: {
        'q': query,
        'limit': limit.toString(),
        'skip': skip.toString(),
      },
    );

    return ProductsResponseDto.fromJson(response);
  }
}
