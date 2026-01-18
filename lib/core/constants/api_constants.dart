class ApiConstants {
  // Base URL
  static const String baseUrl = 'https://dummyjson.com';
  
  // Endpoints
  static const String productsEndpoint = '/products';
  static const String searchProductsEndpoint = '/products/search';
  
  // Default pagination
  static const int defaultLimit = 30;
  static const int defaultSkip = 0;
  
  // Timeout
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
