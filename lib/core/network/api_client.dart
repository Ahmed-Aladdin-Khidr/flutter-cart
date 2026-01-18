import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:riverpod_files/core/constants/api_constants.dart';
import 'package:riverpod_files/core/network/api_exception.dart';

class ApiClient {
  final http.Client _client;

  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParameters);
      
      final response = await _client
          .get(uri)
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> post(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? queryParameters,
  }) async {
    try {
      final uri = _buildUri(endpoint, queryParameters);
      
      final response = await _client
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConstants.connectionTimeout);

      return _handleResponse(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Uri _buildUri(String endpoint, Map<String, String>? queryParameters) {
    final url = '${ApiConstants.baseUrl}$endpoint';
    final uri = Uri.parse(url);
    
    if (queryParameters != null && queryParameters.isNotEmpty) {
      return uri.replace(queryParameters: queryParameters);
    }
    
    return uri;
  }

  Map<String, dynamic> _handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      try {
        return jsonDecode(response.body) as Map<String, dynamic>;
      } catch (e) {
        throw ApiException(
          message: 'Failed to parse response',
          statusCode: response.statusCode,
        );
      }
    } else if (response.statusCode == 401) {
      throw UnauthorizedException();
    } else if (response.statusCode == 404) {
      throw NotFoundException();
    } else if (response.statusCode >= 500) {
      throw ServerException(
        message: 'Server error occurred',
        statusCode: response.statusCode,
      );
    } else {
      throw ApiException(
        message: 'Request failed: ${response.body}',
        statusCode: response.statusCode,
      );
    }
  }

  ApiException _handleError(dynamic error) {
    if (error is ApiException) {
      return error;
    } else if (error is http.ClientException) {
      return NetworkException(message: 'Network error: ${error.message}');
    } else if (error is FormatException) {
      return ApiException(message: 'Invalid data format');
    } else {
      return ApiException(message: 'An unexpected error occurred: $error');
    }
  }

  void dispose() {
    _client.close();
  }
}
