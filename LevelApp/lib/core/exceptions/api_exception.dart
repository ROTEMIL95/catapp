// lib/core/exceptions/api_exception.dart

/// Base exception class for API-related errors
///
/// All API exceptions should extend or be instances of this class
/// for consistent error handling throughout the application.
class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException({
    required this.statusCode,
    required this.message,
  });

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// Exception thrown when network connectivity issues occur
///
/// Status code is 0 to indicate no server response was received.
class NetworkException extends ApiException {
  NetworkException({required String message})
      : super(statusCode: 0, message: message);
}

/// Exception thrown when JSON parsing fails
///
/// Status code is -1 to indicate a parsing error.
class ParseException extends ApiException {
  ParseException({required String message})
      : super(statusCode: -1, message: message);
}

/// Exception thrown when authentication fails (401)
class UnauthorizedException extends ApiException {
  UnauthorizedException()
      : super(statusCode: 401, message: 'Unauthorized access');
}

/// Exception thrown when a resource is not found (404)
class NotFoundException extends ApiException {
  NotFoundException()
      : super(statusCode: 404, message: 'Resource not found');
}
