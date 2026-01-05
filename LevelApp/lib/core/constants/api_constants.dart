// lib/core/constants/api_constants.dart

/// Constants for The Cat API integration
///
/// Contains all API-related configuration including base URLs,
/// endpoints, timeouts, and headers.
class ApiConstants {
  // Prevent instantiation
  ApiConstants._();

  /// Base URL for The Cat API
  static const String baseUrl = 'https://api.thecatapi.com/v1';

  /// Request timeout duration in seconds
  static const int timeout = 30;

  // Endpoints
  /// Get all cat breeds
  static const String breedsEndpoint = '/breeds';

  /// Get specific breed by ID (append breed ID to this endpoint)
  static const String breedByIdEndpoint = '/breeds';

  // API Authentication
  /// The Cat API key for authenticated requests
  /// This provides higher rate limits and access to premium features
  static const String apiKey = 'live_ybsAM15X7Sf5Vg4eyWyq0OT91SM34QcB2OBuGEFrwWatL0Vwfg3polcgYTLHLPgG';

  // Headers
  /// Default headers for all API requests
  static const Map<String, String> defaultHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
    'x-api-key': apiKey,
  };
}
