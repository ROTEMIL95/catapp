// lib/data/services/api_service.dart

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/exceptions/api_exception.dart';
import '../../core/constants/api_constants.dart';

/// Generic API service for handling all HTTP requests
///
/// This service provides type-safe, generic methods for making API calls.
/// It handles response parsing, error handling, and timeouts.
/// NO business logic or UI dependencies - purely for data fetching.
class ApiService {
  final http.Client _client;

  ApiService({http.Client? client}) : _client = client ?? http.Client();

  /// Generic GET request for fetching a single object
  ///
  /// [endpoint] - API endpoint (e.g., '/breeds/abys')
  /// [fromJson] - Factory function to convert JSON to model instance
  /// [headers] - Optional custom headers (merged with default headers)
  ///
  /// Returns a strongly-typed object of type T
  /// Throws [ApiException] on failure
  Future<T> get<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final mergedHeaders = {
        ...ApiConstants.defaultHeaders,
        ...?headers,
      };
      final response = await _client
          .get(uri, headers: mergedHeaders)
          .timeout(const Duration(seconds: ApiConstants.timeout));

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic GET request for fetching a list of objects
  ///
  /// [endpoint] - API endpoint (e.g., '/breeds')
  /// [fromJson] - Factory function to convert JSON to model instance
  /// [headers] - Optional custom headers (merged with default headers)
  ///
  /// Returns a strongly-typed List<T>
  /// Throws [ApiException] on failure
  Future<List<T>> getList<T>({
    required String endpoint,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final mergedHeaders = {
        ...ApiConstants.defaultHeaders,
        ...?headers,
      };
      final response = await _client
          .get(uri, headers: mergedHeaders)
          .timeout(const Duration(seconds: ApiConstants.timeout));

      return _handleListResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Generic POST request for creating resources
  ///
  /// [endpoint] - API endpoint
  /// [body] - Request body as Map
  /// [fromJson] - Factory function to convert JSON to model instance
  /// [headers] - Optional custom headers (merged with default headers)
  ///
  /// Returns a strongly-typed object of type T
  /// Throws [ApiException] on failure
  Future<T> post<T>({
    required String endpoint,
    required Map<String, dynamic> body,
    required T Function(Map<String, dynamic>) fromJson,
    Map<String, String>? headers,
  }) async {
    try {
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpoint');
      final mergedHeaders = {
        ...ApiConstants.defaultHeaders,
        ...?headers,
      };
      final response = await _client
          .post(
            uri,
            headers: mergedHeaders,
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: ApiConstants.timeout));

      return _handleResponse<T>(response, fromJson);
    } catch (e) {
      throw _handleError(e);
    }
  }

  /// Handles HTTP response for single object
  ///
  /// Parses JSON and converts to model using fromJson factory
  /// Throws [ApiException] if status code indicates failure
  T _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final Map<String, dynamic> jsonData = jsonDecode(response.body);
      return fromJson(jsonData);
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Request failed with status: ${response.statusCode}',
      );
    }
  }

  /// Handles HTTP response for list of objects
  ///
  /// Parses JSON array and converts each item to model using fromJson factory
  /// Throws [ApiException] if status code indicates failure
  List<T> _handleListResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((json) => fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: 'Request failed with status: ${response.statusCode}',
      );
    }
  }

  /// Handles errors and converts them to typed exceptions
  ///
  /// Wraps network errors and other exceptions in [ApiException]
  ApiException _handleError(dynamic error) {
    if (error is ApiException) {
      return error;
    } else {
      return ApiException(
        statusCode: 0,
        message: 'Network error: ${error.toString()}',
      );
    }
  }

  /// Dispose of the HTTP client
  ///
  /// Call this when the service is no longer needed
  void dispose() {
    _client.close();
  }
}
