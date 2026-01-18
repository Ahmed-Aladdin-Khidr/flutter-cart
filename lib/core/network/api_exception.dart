class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final dynamic data;

  ApiException({
    required this.message,
    this.statusCode,
    this.data,
  });

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class NetworkException extends ApiException {
  NetworkException({required super.message}) : super(statusCode: null);
}

class ServerException extends ApiException {
  ServerException({required super.message, super.statusCode});
}

class TimeoutException extends ApiException {
  TimeoutException() : super(message: 'Request timeout', statusCode: 408);
}

class UnauthorizedException extends ApiException {
  UnauthorizedException({String message = 'Unauthorized'})
      : super(message: message, statusCode: 401);
}

class NotFoundException extends ApiException {
  NotFoundException({String message = 'Resource not found'})
      : super(message: message, statusCode: 404);
}
