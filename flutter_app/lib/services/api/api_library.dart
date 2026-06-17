import 'dart:io';
import 'package:thinkeducation/services/api/api_client.dart';
import 'package:thinkeducation/services/api/api_models.dart';

/// Main API Library - Simplified interface for making API requests
/// This is the primary interface that should be used throughout the application
class ThinkEducationApi {
  static final ThinkEducationApi _instance = ThinkEducationApi._internal();
  factory ThinkEducationApi() => _instance;
  ThinkEducationApi._internal();

  final ApiClient _client = ApiClient();
  bool _isInitialized = false;

  /// Initialize the API library
  /// Call this once when the app starts
  void initialize({
    String? environment,
    Map<String, String>? globalHeaders,
  }) {
    if (_isInitialized) return;

    _client.initialize(environment: environment);

    if (globalHeaders != null) {
      globalHeaders.forEach((key, value) {
        _client.addGlobalHeader(key, value);
      });
    }

    _isInitialized = true;
  }

  /// Set authentication token
  void setAuthToken(String token) {
    _client.setAuthToken(token);
  }

  /// Check if user is authenticated
  bool get isAuthenticated => _client.isAuthenticated;

  /// Logout and clear authentication
  void logout() {
    _client.logout();
  }

  /// Main method for making API requests
  /// This is the core method that handles all HTTP operations
  Future<ApiResponse<T>> request<T>({
    required String method,
    required String endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    List<String>? filePaths,
    Map<String, String>? fileFields,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    if (!_isInitialized) {
      throw ApiException('API library not initialized. Call ThinkEducationApi().initialize() first.');
    }

    try {
      // Handle file uploads
      if (filePaths != null && filePaths.isNotEmpty) {
        final files = <ApiFile>[];

        for (int i = 0; i < filePaths.length; i++) {
          final fieldName = fileFields?.values.elementAtOrNull(i) ?? 'file_$i';
          files.add(ApiFile(
            field: fieldName,
            file: File(filePaths[i]),
          ));
        }

        return _client.uploadFiles<T>(
          endpoint,
          files: files,
          data: data,
          queryParams: queryParams,
          pathParams: pathParams,
          headers: headers,
          timeout: timeout,
          fromJson: fromJson,
        );
      }

      // Handle regular HTTP requests
      switch (method.toUpperCase()) {
        case 'GET':
          return _client.get<T>(
            endpoint,
            queryParams: queryParams,
            pathParams: pathParams,
            headers: headers,
            timeout: timeout,
            fromJson: fromJson,
          );

        case 'POST':
          return _client.post<T>(
            endpoint,
            data: data,
            queryParams: queryParams,
            pathParams: pathParams,
            headers: headers,
            timeout: timeout,
            fromJson: fromJson,
          );

        case 'PUT':
          return _client.put<T>(
            endpoint,
            data: data,
            queryParams: queryParams,
            pathParams: pathParams,
            headers: headers,
            timeout: timeout,
            fromJson: fromJson,
          );

        case 'DELETE':
          return _client.delete<T>(
            endpoint,
            queryParams: queryParams,
            pathParams: pathParams,
            headers: headers,
            timeout: timeout,
            fromJson: fromJson,
          );

        default:
          throw ApiException('Unsupported HTTP method: $method');
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Request failed: $e');
    }
  }

  // MARK: - Convenience Methods

  /// GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    return request<T>(
      method: 'GET',
      endpoint: endpoint,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    return request<T>(
      method: 'POST',
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// PUT request
  Future<ApiResponse<T>> put<T>(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    return request<T>(
      method: 'PUT',
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    return request<T>(
      method: 'DELETE',
      endpoint: endpoint,
      queryParams: queryParams,
      pathParams: pathParams,
      headers: headers,
      timeout: timeout,
      fromJson: fromJson,
    );
  }

  /// Upload files
  Future<ApiResponse<T>> uploadFiles<T>(
    String endpoint, {
    required List<String> filePaths,
    Map<String, String>? fileFields,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    Duration? timeout,
    T Function(dynamic)? fromJson,
  }) async {
    return request<T>(
      method: 'POST',
      endpoint: endpoint,
      data: data,
      queryParams: queryParams,
      pathParams: pathParams,
      filePaths: filePaths,
      fileFields: fileFields,
      headers: headers,
      timeout: timeout,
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

  // MARK: - Pagination Helper

  /// Get paginated list with automatic pagination handling
  Future<ApiResponse<List<T>>> getPaginatedList<T>(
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

  /// Get all pages automatically (use with caution for large datasets)
  Future<ApiResponse<List<T>>> getAllPages<T>(
    String endpoint, {
    int? limit,
    String? search,
    Map<String, dynamic>? filters,
    Map<String, dynamic>? pathParams,
    required T Function(dynamic) fromJson,
  }) async {
    final allItems = <T>[];
    int page = 1;
    const maxLimit = 100; // Safety limit
    final actualLimit = limit ?? 20;

    while (allItems.length < maxLimit) {
      final response = await getPaginatedList<T>(
        endpoint,
        page: page,
        limit: actualLimit,
        search: search,
        filters: filters,
        pathParams: pathParams,
        fromJson: fromJson,
      );

      if (!response.isSuccess || response.data == null) {
        break;
      }

      allItems.addAll(response.data!);

      // Check if there are more pages
      if (response.meta?.hasNextPage != true || response.data!.length < actualLimit) {
        break;
      }

      page++;
    }

    return ApiResponse.success(
      data: allItems,
      message: 'All pages loaded successfully',
      statusCode: 200,
    );
  }

  // MARK: - CRUD Helpers

  /// Create item
  Future<ApiResponse<T>> createItem<T>(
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

  /// Get item by ID
  Future<ApiResponse<T>> getItem<T>(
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

  /// Update item
  Future<ApiResponse<T>> updateItem<T>(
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

  /// Delete item
  Future<ApiResponse<bool>> deleteItem(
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

  /// Dispose resources
  void dispose() {
    _client.dispose();
  }
}