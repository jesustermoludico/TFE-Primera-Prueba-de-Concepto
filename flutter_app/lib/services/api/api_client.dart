import 'dart:io';
import 'package:thinkeducation/services/api/api_service.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/api_interceptor.dart';

/// High-level API client with convenience methods
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final ApiService _apiService = ApiService();

  /// Initialize the API client
  void initialize({String? environment}) {
    _apiService.initialize(environment: environment);
  }

  /// Set authentication token
  void setAuthToken(String token) {
    ApiInterceptor.setAuthToken(token);
  }

  /// Set refresh token
  void setRefreshToken(String token) {
    ApiInterceptor.setRefreshToken(token);
  }

  /// Clear authentication
  void logout() {
    ApiInterceptor.logout();
  }

  /// Check if user is authenticated
  bool get isAuthenticated => ApiInterceptor.isAuthenticated;

  /// Add global header
  void addGlobalHeader(String key, String value) {
    ApiInterceptor.addGlobalHeader(key, value);
  }

  // MARK: - Generic HTTP Methods

  /// Make a GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    final request = ApiRequest(
      endpoint: endpoint,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
    );

    return _apiService.get<T>(request, fromJson: fromJson);
  }

  /// Make a POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    final request = ApiRequest(
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
    );

    return _apiService.post<T>(request, fromJson: fromJson);
  }

  /// Make a PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    final request = ApiRequest(
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
    );

    return _apiService.put<T>(request, fromJson: fromJson);
  }

  /// Make a DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    final request = ApiRequest(
      endpoint: endpoint,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
    );

    return _apiService.delete<T>(request, fromJson: fromJson);
  }

  /// Upload files
  Future<ApiResponse<T>> uploadFiles<T>(
    String endpoint, {
    required List<ApiFile> files,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    final request = ApiRequest(
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      files: files,
      timeout: timeout,
    );

    return _apiService.uploadFiles<T>(request, fromJson: fromJson);
  }

  // MARK: - Convenience Methods for Common Operations

  /// Get paginated list
  Future<ApiResponse<List<T>>> getList<T>(
    String endpoint, {
    int? page,
    int? limit,
    String? search,
    Map<String, dynamic>? filters,
    Map<String, dynamic>? pathParams,
    required T Function(dynamic) fromJson,
  }) async {
    final queryParams = <String, dynamic>{};

    if (page != null) queryParams['page'] = page;
    if (limit != null) queryParams['limit'] = limit;
    if (search != null && search.isNotEmpty) queryParams['search'] = search;
    if (filters != null) queryParams.addAll(filters);

    final response = await get<List<dynamic>>(
      endpoint,
      queryParams: queryParams,
      pathParams: pathParams,
    );

    if (response.isSuccess && response.data != null) {
      final items = response.data!.map((item) => fromJson(item)).toList();
      return ApiResponse.success(
        data: items,
        message: response.message,
        statusCode: response.statusCode,
        headers: response.headers,
        meta: response.meta,
      );
    }

    return ApiResponse.error(   
      message: response.message ?? 'Failed to fetch list',
      statusCode: response.statusCode,
      errors: response.errors,
    );
  }

  /// Get single item by ID
  Future<ApiResponse<T>> getById<T>(
    String endpoint,
    String id, {
    Map<String, dynamic>? queryParams,
    required T Function(dynamic) fromJson,
  }) async {
    return get<T>(
      endpoint,
      pathParams: {'id': id},
      queryParams: queryParams,
      fromJson: fromJson,
    );
  }

  /// Create new item
  Future<ApiResponse<T>> create<T>(
    String endpoint,
    Map<String, dynamic> data, {
    required T Function(dynamic) fromJson,
  }) async {
    return post<T>(
      endpoint,
      data: data,
      fromJson: fromJson,
    );
  }

  /// Update existing item
  Future<ApiResponse<T>> update<T>(
    String endpoint,
    String id,
    Map<String, dynamic> data, {
    required T Function(dynamic) fromJson,
  }) async {
    return put<T>(
      endpoint,
      pathParams: {'id': id},
      data: data,
      fromJson: fromJson,
    );
  }

  /// Delete item by ID
  Future<ApiResponse<bool>> deleteById(
    String endpoint,
    String id,
  ) async {
    final response = await delete<Map<String, dynamic>>(
      endpoint,
      pathParams: {'id': id},
    );

    return ApiResponse<bool>(
      success: response.success,
      data: response.success,
      message: response.message,
      statusCode: response.statusCode,
      headers: response.headers,
      errors: response.errors,
    );
  }

  /// Upload single file
  Future<ApiResponse<T>> uploadFile<T>(
    String endpoint,
    String fieldName,
    String filePath, {
    String? filename,
    String? mimeType,
    Map<String, dynamic>? additionalData,
    required T Function(dynamic) fromJson,
  }) async {
    final file = ApiFile(
      field: fieldName,
      file: File(filePath),
      filename: filename,
      mimeType: mimeType,
    );

    return uploadFiles<T>(
      endpoint,
      files: [file],
      data: additionalData,
      fromJson: fromJson,
    );
  }

  /// Upload multiple files
  Future<ApiResponse<T>> uploadMultipleFiles<T>(
    String endpoint,
    Map<String, String> filePaths, {
    Map<String, dynamic>? additionalData,
    required T Function(dynamic) fromJson,
  }) async {
    final files = filePaths.entries.map((entry) {
      return ApiFile(
        field: entry.key,
        file: File(entry.value),
      );
    }).toList();

    return uploadFiles<T>(
      endpoint,
      files: files,
      data: additionalData,
      fromJson: fromJson,
    );
  }

  // MARK: - Authentication Methods

  /// Login with credentials
  Future<ApiResponse<Map<String, dynamic>>> login(
    String email,
    String password,
  ) async {
    final response = await post<Map<String, dynamic>>(
      'login',
      data: {
        'email': email,
        'password': password,
      },
    );

    if (response.isSuccess && response.data != null) {
      final data = response.data!;
      if (data['access_token'] != null) {
        setAuthToken(data['access_token']);
      }
      if (data['refresh_token'] != null) {
        setRefreshToken(data['refresh_token']);
      }
    }

    return response;
  }

  /// Register new user
  Future<ApiResponse<Map<String, dynamic>>> register(
    Map<String, dynamic> userData,
  ) async {
    return post<Map<String, dynamic>>(
      'register',
      data: userData,
    );
  }

  /// Logout current user
  Future<ApiResponse<bool>> logoutUser() async {
    final response = await post<Map<String, dynamic>>('logout');
    logout(); // Clear local tokens
    return ApiResponse<bool>(
      success: response.success,
      data: response.success,
      message: response.message,
      statusCode: response.statusCode,
    );
  }

  /// Dispose resources
  void dispose() {
    _apiService.dispose();
  }
}