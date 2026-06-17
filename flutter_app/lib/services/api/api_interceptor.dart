import 'dart:convert';
import 'package:http/http.dart' as http;

/// API interceptor for handling authentication and common headers
class ApiInterceptor {
  static String? _authToken;
  static String? _refreshToken;
  static Map<String, String> _globalHeaders = {};

  /// Set authentication token
  static void setAuthToken(String token) {
    _authToken = token;
  }

  /// Set refresh token
  static void setRefreshToken(String token) {
    _refreshToken = token;
  }

  /// Get current auth token
  static String? get authToken => _authToken;

  /// Get current refresh token
  static String? get refreshToken => _refreshToken;

  /// Clear all tokens
  static void clearTokens() {
    _authToken = null;
    _refreshToken = null;
  }

  /// Set global headers that will be added to all requests
  static void setGlobalHeaders(Map<String, String> headers) {
    _globalHeaders = headers;
  }

  /// Add a global header
  static void addGlobalHeader(String key, String value) {
    _globalHeaders[key] = value;
  }

  /// Remove a global header
  static void removeGlobalHeader(String key) {
    _globalHeaders.remove(key);
  }

  /// Get all headers including auth and global headers
  static Map<String, String> getAllHeaders([Map<String, String>? additionalHeaders]) {
    final headers = <String, String>{};

    // Add global headers
    headers.addAll(_globalHeaders);

    // Add auth header if token exists
    if (_authToken != null) {
      headers['Authorization'] = 'Bearer $_authToken';
    }

    // Add additional headers
    if (additionalHeaders != null) {
      headers.addAll(additionalHeaders);
    }

    return headers;
  }

  /// Check if user is authenticated
  static bool get isAuthenticated => _authToken != null;

  /// Intercept request to add headers and handle auth
  static http.Request interceptRequest(http.Request request) {
    // Add all headers to the request
    final allHeaders = getAllHeaders();
    request.headers.addAll(allHeaders);

    return request;
  }

  /// Intercept response to handle common errors and token refresh
  static Future<http.Response> interceptResponse(
    http.Response response,
    Future<http.Response> Function() retryRequest,
  ) async {
    // Handle 401 Unauthorized - try to refresh token
    if (response.statusCode == 401 && _refreshToken != null) {
      final refreshed = await _tryRefreshToken();
      if (refreshed) {
        // Retry the original request with new token
        return await retryRequest();
      } else {
        // Refresh failed, clear tokens
        clearTokens();
      }
    }

    return response;
  }

  /// Try to refresh the authentication token
  static Future<bool> _tryRefreshToken() async {
    if (_refreshToken == null) return false;

    try {
      final response = await http.post(
        Uri.parse('${_getBaseUrl()}/auth/refresh'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_refreshToken',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['access_token'] != null) {
          setAuthToken(data['access_token']);
          if (data['refresh_token'] != null) {
            setRefreshToken(data['refresh_token']);
          }
          return true;
        }
      }
    } catch (e) {
      // Refresh failed
      print('Token refresh failed: $e');
    }

    return false;
  }

  /// Get base URL (this would typically come from your config)
  static String _getBaseUrl() {
    // This should be imported from your API config
    return 'https://api.thinkeducation.com/v1';
  }

  /// Handle logout - clear all authentication data
  static void logout() {
    clearTokens();
    _globalHeaders.clear();
  }
}