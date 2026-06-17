import 'dart:io';

/// Generic API request model
class ApiRequest {
  final String endpoint;
  final Map<String, dynamic>? data;
  final Map<String, dynamic>? queryParams;
  final Map<String, dynamic>? pathParams;
  final Map<String, String>? headers;
  final List<ApiFile>? files;
  final Duration? timeout;

  const ApiRequest({
    required this.endpoint,
    this.data,
    this.queryParams,
    this.pathParams,
    this.headers,
    this.files,
    this.timeout,
  });

  ApiRequest copyWith({
    String? endpoint,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParams,
    Map<String, dynamic>? pathParams,
    Map<String, String>? headers,
    List<ApiFile>? files,
    Duration? timeout,
  }) {
    return ApiRequest(
      endpoint: endpoint ?? this.endpoint,
      data: data ?? this.data,
      queryParams: queryParams ?? this.queryParams,
      pathParams: pathParams ?? this.pathParams,
      headers: headers ?? this.headers,
      files: files ?? this.files,
      timeout: timeout ?? this.timeout,
    );
  }

  /// Check if request has files to upload
  bool get hasFiles => files != null && files!.isNotEmpty;

  /// Check if request has data
  bool get hasData => data != null && data!.isNotEmpty;

  /// Check if request has query parameters
  bool get hasQueryParams => queryParams != null && queryParams!.isNotEmpty;

  /// Check if request has path parameters
  bool get hasPathParams => pathParams != null && pathParams!.isNotEmpty;
}

/// File model for uploads
class ApiFile {
  final String field;
  final File file;
  final String? filename;
  final String? mimeType;

  const ApiFile({
    required this.field,
    required this.file,
    this.filename,
    this.mimeType,
  });

  String get actualFilename => filename ?? file.path.split('/').last;
  String get actualMimeType => mimeType ?? _getMimeType(actualFilename);

  static String _getMimeType(String filename) {
    final extension = filename.toLowerCase().split('.').last;
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'pdf':
        return 'application/pdf';
      case 'doc':
        return 'application/msword';
      case 'docx':
        return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
      case 'txt':
        return 'text/plain';
      default:
        return 'application/octet-stream';
    }
  }
}

/// Generic API response model
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final Map<String, dynamic>? errors;
  final int statusCode;
  final Map<String, String>? headers;
  final ApiMeta? meta;

  const ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.errors,
    required this.statusCode,
    this.headers,
    this.meta,
  });

  factory ApiResponse.success({
    required T data,
    String? message,
    int statusCode = 200,
    Map<String, String>? headers,
    ApiMeta? meta,
  }) {
    return ApiResponse<T>(
      success: true,
      data: data,
      message: message,
      statusCode: statusCode,
      headers: headers,
      meta: meta,
    );
  }

  factory ApiResponse.error({
    required String message,
    Map<String, dynamic>? errors,
    int statusCode = 500,
    Map<String, String>? headers,
  }) {
    return ApiResponse<T>(
      success: false,
      message: message,
      errors: errors,
      statusCode: statusCode,
      headers: headers,
    );
  }

  bool get isSuccess => success && statusCode >= 200 && statusCode < 300;
  bool get isError => !success || statusCode >= 400;
  bool get isClientError => statusCode >= 400 && statusCode < 500;
  bool get isServerError => statusCode >= 500;
}

/// Pagination meta information
class ApiMeta {
  final int? currentPage;
  final int? totalPages;
  final int? totalItems;
  final int? itemsPerPage;
  final bool? hasNextPage;
  final bool? hasPreviousPage;

  const ApiMeta({
    this.currentPage,
    this.totalPages,
    this.totalItems,
    this.itemsPerPage,
    this.hasNextPage,
    this.hasPreviousPage,
  });

  factory ApiMeta.fromJson(Map<String, dynamic> json) {
    return ApiMeta(
      currentPage: json['current_page'],
      totalPages: json['total_pages'],
      totalItems: json['total_items'],
      itemsPerPage: json['items_per_page'],
      hasNextPage: json['has_next_page'],
      hasPreviousPage: json['has_previous_page'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'current_page': currentPage,
      'total_pages': totalPages,
      'total_items': totalItems,
      'items_per_page': itemsPerPage,
      'has_next_page': hasNextPage,
      'has_previous_page': hasPreviousPage,
    };
  }
}

/// Exception classes for API errors
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  const ApiException(this.message, {this.statusCode, this.errors});

  @override
  String toString() => 'ApiException: $message (Status: $statusCode)';
}

class NetworkException extends ApiException {
  const NetworkException(String message) : super(message);
}

class TimeoutException extends ApiException {
  const TimeoutException(String message) : super(message);
}

class AuthenticationException extends ApiException {
  const AuthenticationException(String message) : super(message, statusCode: 401);
}

class AuthorizationException extends ApiException {
  const AuthorizationException(String message) : super(message, statusCode: 403);
}

class NotFoundException extends ApiException {
  const NotFoundException(String message) : super(message, statusCode: 404);
}

class ValidationException extends ApiException {
  const ValidationException(String message, {Map<String, dynamic>? errors})
      : super(message, statusCode: 422, errors: errors);
}

class ServerException extends ApiException {
  const ServerException(String message) : super(message, statusCode: 500);
}