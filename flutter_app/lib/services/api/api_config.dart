class ApiConfig {
  static const String baseUrl = 'https://jesusvillarroya.com/think_education/public';
  static const String apiVersion = 'api';
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const Duration uploadTimeout = Duration(minutes: 5);

  // Environment-specific configuration
  static const Map<String, String> environments = {
    'development': 'https://jesusvillarroya.com/think_education/public',
    'staging': 'https://jesusvillarroya.com/think_education/public',
    'production': 'https://jesusvillarroya.com/think_education/public',
  };

  // Default headers
  static const Map<String, String> defaultHeaders = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    'X-App-Version': '1.0.0',
    'X-Platform': 'flutter',
  };

  /// Get endpoint URL by importing from centralized endpoints file
  /// This is now deprecated - use ApiEndpoints class instead
  @Deprecated('Use ApiEndpoints class for centralized endpoint management')
  static const Map<String, String> endpoints = {};

  /// Get the full URL for an endpoint
  static String getFullUrl(String endpoint, {String? environment}) {
    final baseUrl = environment != null
        ? environments[environment] ?? ApiConfig.baseUrl
        : ApiConfig.baseUrl;
    return '$baseUrl$endpoint';
  }

  /// Replace path parameters in endpoint
  static String replacePathParams(String endpoint, Map<String, dynamic> params) {
    String processedEndpoint = endpoint;
    params.forEach((key, value) {
      processedEndpoint = processedEndpoint.replaceAll('{$key}', value.toString());
    });
    return processedEndpoint;
  }
}