import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:thinkeducation/services/api/api_config.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/services/api/api_interceptor.dart';
import 'package:thinkeducation/services/api/endpoints.dart';

/// Core API service class for making HTTP requests
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  // HTTP client instance
  late HttpClient _httpClient;
  String? _environment;

  /// Initialize the API service
  void initialize({String? environment}) {
    _environment = environment;
    _httpClient = HttpClient()
      ..connectionTimeout = ApiConfig.defaultTimeout
      ..idleTimeout = ApiConfig.defaultTimeout;
  }

  /// Get the current environment
  String get environment => _environment ?? 'production';

  /// Make a GET request
  Future<ApiResponse<T>> get<T>(ApiRequest request, {T Function(dynamic)? fromJson}) async {
    return _makeRequest<T>(method: 'GET', request: request, fromJson: fromJson);
  }

  /// Make a POST request
  Future<ApiResponse<T>> post<T>(ApiRequest request, {T Function(dynamic)? fromJson}) async {
    return _makeRequest<T>(method: 'POST', request: request, fromJson: fromJson);
  }

  /// Make a PUT request
  Future<ApiResponse<T>> put<T>(ApiRequest request, {T Function(dynamic)? fromJson}) async {
    return _makeRequest<T>(method: 'PUT', request: request, fromJson: fromJson);
  }

  /// Make a DELETE request
  Future<ApiResponse<T>> delete<T>(ApiRequest request, {T Function(dynamic)? fromJson}) async {
    return _makeRequest<T>(method: 'DELETE', request: request, fromJson: fromJson);
  }

  /// Upload files with multipart/form-data
  Future<ApiResponse<T>> uploadFiles<T>(ApiRequest request, {T Function(dynamic)? fromJson}) async {
    if (!request.hasFiles) {
      throw ApiException('No files provided for upload');
    }

    return _makeMultipartRequest<T>(request: request, fromJson: fromJson);
  }

  /// Core method for making HTTP requests
  Future<ApiResponse<T>> _makeRequest<T>({required String method, required ApiRequest request, T Function(dynamic)? fromJson}) async {
    try {
      // 1) Endpoint + path params
      String endpoint = request.endpoint;
      if (request.hasPathParams) {
        endpoint = ApiEndpoints.replacePathParams(request.endpoint, request.pathParams!);
      }

      // 2) URL
      final url = _buildUrl(endpoint, request.queryParams);
      final uri = Uri.parse(url);
      debugPrint('Making $method request to $url');

      // 3) Abrir request
      HttpClientRequest httpRequest = await _httpClient.openUrl(method, uri);
      httpRequest.followRedirects = false; // importante para no cambiar el método

      // 4) Headers por defecto (tipo Postman)
      final defaultHeaders = <String, String>{HttpHeaders.acceptHeader: '*/*', HttpHeaders.cacheControlHeader: 'no-cache', HttpHeaders.connectionHeader: 'keep-alive'};

      // 5) Mezclar headers (defaults + interceptor + request)
      final mergedHeaders = {...defaultHeaders, ...ApiInterceptor.getAllHeaders(request.headers), if (request.headers != null) ...request.headers!};

      // 6) Aplicar headers (sin tocar host/content-length)
      mergedHeaders.forEach((key, value) {
        final k = key.toLowerCase();
        if (k != 'host' && k != 'content-length') {
          httpRequest.headers.set(key, value);
        }
      });

      // 7) Body: forzar Content-Length (evita chunked)
      List<int>? bodyBytes;
      if (method != 'GET' && request.hasData) {
        final jsonStr = json.encode(request.data);
        bodyBytes = utf8.encode(jsonStr);
        httpRequest.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
        httpRequest.contentLength = bodyBytes.length; // <- evita chunked
        httpRequest.add(bodyBytes);
      } else {
        // Métodos sin body (o GET): Content-Length: 0
        httpRequest.contentLength = 0;
      }

      // 8) Enviar
      HttpClientResponse httpResponse = await httpRequest.close();

      // 9) Gestionar redirecciones manualmente (301/302/303/307/308)
      if ([301, 302, 303, 307, 308].contains(httpResponse.statusCode)) {
        final location = httpResponse.headers.value(HttpHeaders.locationHeader);
        if (location != null) {
          final redirectedUri = Uri.parse(location);
          debugPrint('Following redirect (${httpResponse.statusCode}) to $redirectedUri with same method');

          // Reintento manual preservando método y body
          final retryReq = await _httpClient.openUrl(method, redirectedUri);
          retryReq.followRedirects = false;

          // Reaplicar headers
          mergedHeaders.forEach((key, value) {
            final k = key.toLowerCase();
            if (k != 'host' && k != 'content-length') {
              retryReq.headers.set(key, value);
            }
          });

          if (method != 'GET' && bodyBytes != null) {
            retryReq.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
            retryReq.contentLength = bodyBytes.length;
            retryReq.add(bodyBytes);
          } else {
            retryReq.contentLength = 0;
          }

          httpResponse = await retryReq.close();
        }
      }

      // 10) Leer respuesta
      final responseBody = await _readResponse(httpResponse);
      debugPrint('RAW ${httpResponse.statusCode}: $responseBody');

      // 11) Parsear
      return _parseResponse<T>(statusCode: httpResponse.statusCode, body: responseBody, headers: _extractHeaders(httpResponse.headers), fromJson: fromJson);
    } on SocketException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } on HttpException catch (e) {
      throw ApiException('HTTP error: ${e.message}');
    } on FormatException catch (e) {
      throw ApiException('Invalid response format: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Unexpected error: $e');
    }
  }

  /// Make multipart request for file uploads
  Future<ApiResponse<T>> _makeMultipartRequest<T>({required ApiRequest request, T Function(dynamic)? fromJson}) async {
    try {
      // Process endpoint
      String endpoint = request.endpoint;
      if (request.hasPathParams) {
        endpoint = ApiEndpoints.replacePathParams(request.endpoint, request.pathParams!);
      }

      // Build URL
      final url = _buildUrl(endpoint, request.queryParams);
      final uri = Uri.parse(url);

      // Create multipart request
      final httpRequest = await _httpClient.openUrl('POST', uri);

      // Set boundary for multipart
      final boundary = 'dart-http-boundary-${DateTime.now().millisecondsSinceEpoch}';

      // Add headers
      final headers = ApiInterceptor.getAllHeaders(request.headers);
      headers['Content-Type'] = 'multipart/form-data; boundary=$boundary';
      headers.forEach((key, value) {
        httpRequest.headers.set(key, value);
      });

      // Build multipart body
      final multipartData = <int>[];

      // Add form fields
      if (request.hasData) {
        request.data!.forEach((key, value) {
          multipartData.addAll(_buildFormField(boundary, key, value.toString()));
        });
      }

      // Add files
      for (final apiFile in request.files!) {
        multipartData.addAll(await _buildFileField(boundary, apiFile));
      }

      // Add closing boundary
      multipartData.addAll('--$boundary--\r\n'.codeUnits);

      // Write data
      httpRequest.add(multipartData);

      // Send request
      final httpResponse = await httpRequest.close();

      // Read response
      final responseBody = await _readResponse(httpResponse);

      // Parse response
      return _parseResponse<T>(statusCode: httpResponse.statusCode, body: responseBody, headers: _extractHeaders(httpResponse.headers), fromJson: fromJson);
    } on SocketException catch (e) {
      throw NetworkException('Network error: ${e.message}');
    } on HttpException catch (e) {
      throw ApiException('HTTP error: ${e.message}');
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('File upload error: $e');
    }
  }

  /// Build URL with query parameters
  String _buildUrl(String endpoint, Map<String, dynamic>? queryParams) {
    final baseUrl = ApiConfig.getFullUrl(endpoint, environment: _environment);

    if (queryParams == null || queryParams.isEmpty) {
      return baseUrl;
    }

    final uri = Uri.parse(baseUrl);
    final newUri = uri.replace(queryParameters: queryParams.map((key, value) => MapEntry(key, value.toString())));

    return newUri.toString();
  }

  /// Read HTTP response body
  Future<String> _readResponse(HttpClientResponse response) async {
    final responseData = await response.transform(utf8.decoder).join();
    return responseData;
  }

  /// Extract headers from HTTP response
  Map<String, String> _extractHeaders(HttpHeaders headers) {
    final extractedHeaders = <String, String>{};
    headers.forEach((name, values) {
      extractedHeaders[name] = values.join(', ');
    });
    return extractedHeaders;
  }

  /// Parse API response
  ApiResponse<T> _parseResponse<T>({required int statusCode, required String body, required Map<String, String> headers, T Function(dynamic)? fromJson}) {
    try {
      // Try to parse JSON
      dynamic jsonData;
      if (body.isNotEmpty) {
        jsonData = json.decode(body);
        debugPrint("YO1: ${jsonData.toString()}");
      }

      debugPrint("YO2 Response Status: $statusCode");
      // Handle success responses
      if (statusCode >= 200 && statusCode < 300) {
        T? data;

        // Check for server response format with status and data
        if (jsonData is Map<String, dynamic>) {
          // Handle server response format: { "status": "success", "data": [...] }
          if (jsonData.containsKey('status')) {
            if (jsonData['status'] == 'success') {
              // Return the complete response for Map<String, dynamic> type
              // This allows the model's fromServerResponse method to handle parsing
              data = jsonData as T?;
            } else {
              // Handle server error response
              String errorMessage = jsonData['message'] ?? 'Server error';
              return ApiResponse.error(message: errorMessage, statusCode: statusCode, headers: headers);
            }
          } else {
            // Fallback to original logic for backwards compatibility
            if (fromJson != null && jsonData.containsKey('data')) {
              data = fromJson(jsonData['data']);
            } else if (fromJson != null) {
              data = fromJson(jsonData);
            } else {
              data = jsonData as T?;
            }
          }
        } else {
          data = jsonData as T?;
        }

        // Extract meta information
        ApiMeta? meta;
        if (jsonData is Map<String, dynamic> && jsonData.containsKey('meta')) {
          meta = ApiMeta.fromJson(jsonData['meta']);
        }

        if (data != null) {
          return ApiResponse.success(data: data, message: jsonData is Map ? jsonData['message'] : null, statusCode: statusCode, headers: headers, meta: meta);
        } else {
          return ApiResponse.error(message: 'No data received', statusCode: statusCode, headers: headers);
        }
      }

      // Handle error responses
      String message = 'Request failed';
      Map<String, dynamic>? errors;

      if (jsonData is Map<String, dynamic>) {
        message = jsonData['message'] ?? jsonData['error'] ?? message;
        errors = jsonData['errors'];
      }

      // Throw specific exceptions based on status code
      switch (statusCode) {
        case 401:
          throw AuthenticationException(message);
        case 403:
          throw AuthorizationException(message);
        case 404:
          throw NotFoundException(message);
        case 422:
          throw ValidationException(message, errors: errors);
        case >= 500:
          throw ServerException(message);
        default:
          throw ApiException(message, statusCode: statusCode, errors: errors);
      }
    } catch (e) {
      if (e is ApiException) rethrow;

      // Handle non-JSON responses
      return ApiResponse.error(message: 'Failed to parse response: $e', statusCode: statusCode, headers: headers);
    }
  }

  /// Build form field for multipart data
  List<int> _buildFormField(String boundary, String name, String value) {
    final field =
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="$name"\r\n'
        '\r\n'
        '$value\r\n';
    return field.codeUnits;
  }

  /// Build file field for multipart data
  Future<List<int>> _buildFileField(String boundary, ApiFile apiFile) async {
    final fileBytes = await apiFile.file.readAsBytes();

    final header =
        '--$boundary\r\n'
        'Content-Disposition: form-data; name="${apiFile.field}"; filename="${apiFile.actualFilename}"\r\n'
        'Content-Type: ${apiFile.actualMimeType}\r\n'
        '\r\n';

    final footer = '\r\n';

    return [...header.codeUnits, ...fileBytes, ...footer.codeUnits];
  }

  /// Close the HTTP client
  void dispose() {
    // _httpClient.close();
   // Así, aunque las pantallas llamen a dispose(), no se destruirá.
  }
}
