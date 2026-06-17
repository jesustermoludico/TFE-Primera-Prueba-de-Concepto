import 'dart:io';
import 'package:thinkeducation/services/api/api_client.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/models/student.dart';
import 'package:thinkeducation/models/course.dart';

/// Examples of how to use the API library
class ApiUsageExamples {
  final ApiClient _apiClient = ApiClient();

  /// Initialize the API client
  void initializeApi() {
    // Initialize with environment (optional)
    _apiClient.initialize(environment: 'development');

    // Add global headers (optional)
    _apiClient.addGlobalHeader('X-App-Version', '1.0.0');
    _apiClient.addGlobalHeader('X-Platform', 'flutter');
  }

  /// Example: Authentication
  Future<void> authenticationExample() async {
    try {
      // Login
      final loginResponse = await _apiClient.login(
        'user@example.com',
        'password123',
      );

      if (loginResponse.isSuccess) {
        print('Login successful!');
        print('User data: ${loginResponse.data}');
        // Tokens are automatically set in the client
      } else {
        print('Login failed: ${loginResponse.message}');
      }

      // Register
      final registerResponse = await _apiClient.register({
        'firstName': 'John',
        'lastName': 'Doe',
        'email': 'john.doe@example.com',
        'password': 'password123',
        'confirmPassword': 'password123',
      });

      if (registerResponse.isSuccess) {
        print('Registration successful!');
      }

    } catch (e) {
      if (e is AuthenticationException) {
        print('Authentication error: ${e.message}');
      } else if (e is ValidationException) {
        print('Validation error: ${e.message}');
        print('Field errors: ${e.errors}');
      } else {
        print('Unexpected error: $e');
      }
    }
  }

  /// Example: GET requests
  Future<void> getRequestsExample() async {
    try {
      // Simple GET request
      final response = await _apiClient.get<List<dynamic>>(
        'students',
        queryParams: {
          'page': 1,
          'limit': 10,
          'search': 'john',
        },
      );

      if (response.isSuccess) {
        print('Students fetched: ${response.data?.length}');
      }

      // GET with custom parsing
      final studentsResponse = await _apiClient.getList<Student>(
        'students',
        page: 1,
        limit: 20,
        search: 'active students',
        filters: {'isActive': true},
        fromJson: (json) => Student.fromJson(json),
      );

      if (studentsResponse.isSuccess) {
        for (final student in studentsResponse.data!) {
          print('Student: ${student.fullName}');
        }
      }

      // GET single item by ID
      final studentResponse = await _apiClient.getById<Student>(
        'student_detail',
        '12345',
        fromJson: (json) => Student.fromJson(json),
      );

      if (studentResponse.isSuccess) {
        print('Student details: ${studentResponse.data?.fullName}');
      }

    } catch (e) {
      print('GET request error: $e');
    }
  }

  /// Example: POST requests
  Future<void> postRequestsExample() async {
    try {
      // Create new student
      final newStudentData = {
        'firstName': 'Jane',
        'lastName': 'Smith',
        'email': 'jane.smith@example.com',
        'phoneNumber': '+1234567890',
        'dateOfBirth': '1995-06-15',
        'enrollmentNumber': 'EST2024005',
      };

      final createResponse = await _apiClient.create<Student>(
        'students',
        newStudentData,
        fromJson: (json) => Student.fromJson(json),
      );

      if (createResponse.isSuccess) {
        print('Student created: ${createResponse.data?.fullName}');
      }

      // Simple POST with custom endpoint
      final customResponse = await _apiClient.post<Map<String, dynamic>>(
        'custom_endpoint',
        data: {
          'action': 'process',
          'parameters': ['param1', 'param2'],
        },
      );

      if (customResponse.isSuccess) {
        print('Custom action result: ${customResponse.data}');
      }

    } catch (e) {
      print('POST request error: $e');
    }
  }

  /// Example: PUT requests
  Future<void> putRequestsExample() async {
    try {
      // Update student
      final updateData = {
        'firstName': 'Jane',
        'lastName': 'Smith-Updated',
        'phoneNumber': '+1234567891',
        'isActive': true,
      };

      final updateResponse = await _apiClient.update<Student>(
        'student_detail',
        '12345',
        updateData,
        fromJson: (json) => Student.fromJson(json),
      );

      if (updateResponse.isSuccess) {
        print('Student updated: ${updateResponse.data?.fullName}');
      }

    } catch (e) {
      print('PUT request error: $e');
    }
  }

  /// Example: DELETE requests
  Future<void> deleteRequestsExample() async {
    try {
      // Delete student
      final deleteResponse = await _apiClient.deleteById(
        'student_detail',
        '12345',
      );

      if (deleteResponse.isSuccess) {
        print('Student deleted successfully');
      }

      // Custom DELETE with query parameters
      final customDeleteResponse = await _apiClient.delete<Map<String, dynamic>>(
        'bulk_delete',
        queryParams: {
          'ids': '1,2,3,4,5',
          'confirm': true,
        },
      );

      if (customDeleteResponse.isSuccess) {
        print('Bulk delete completed');
      }

    } catch (e) {
      print('DELETE request error: $e');
    }
  }

  /// Example: File uploads
  Future<void> fileUploadExample() async {
    try {
      // Upload single file
      final uploadResponse = await _apiClient.uploadFile<Map<String, dynamic>>(
        'student_avatar',
        'avatar',
        '/path/to/avatar.jpg',
        filename: 'student_avatar.jpg',
        mimeType: 'image/jpeg',
        additionalData: {
          'studentId': '12345',
          'description': 'Student profile picture',
        },
        fromJson: (json) => json as Map<String, dynamic>,
      );

      if (uploadResponse.isSuccess) {
        print('File uploaded: ${uploadResponse.data?['url']}');
      }

      // Upload multiple files
      final multiUploadResponse = await _apiClient.uploadMultipleFiles<Map<String, dynamic>>(
        'course_materials',
        {
          'document': '/path/to/document.pdf',
          'image': '/path/to/image.png',
          'video': '/path/to/video.mp4',
        },
        additionalData: {
          'courseId': '67890',
          'category': 'learning_materials',
        },
        fromJson: (json) => json as Map<String, dynamic>,
      );

      if (multiUploadResponse.isSuccess) {
        print('Multiple files uploaded successfully');
      }

      // Manual file upload with ApiFile objects
      final files = [
        ApiFile(
          field: 'profile_picture',
          file: File('/path/to/profile.jpg'),
          filename: 'profile.jpg',
          mimeType: 'image/jpeg',
        ),
        ApiFile(
          field: 'resume',
          file: File('/path/to/resume.pdf'),
          filename: 'resume.pdf',
          mimeType: 'application/pdf',
        ),
      ];

      final manualUploadResponse = await _apiClient.uploadFiles<Map<String, dynamic>>(
        'upload_documents',
        files: files,
        data: {
          'userId': '12345',
          'category': 'personal_documents',
        },
        pathParams: {'id': '12345'},
        fromJson: (json) => json as Map<String, dynamic>,
      );

      if (manualUploadResponse.isSuccess) {
        print('Manual upload completed');
      }

    } catch (e) {
      print('File upload error: $e');
    }
  }

  /// Example: Error handling
  Future<void> errorHandlingExample() async {
    try {
      final response = await _apiClient.get<Student>(
        'student_detail',
        pathParams: {'id': 'nonexistent'},
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        print('Student found: ${response.data?.fullName}');
      }

    } catch (e) {
      // Handle specific API exceptions
      if (e is AuthenticationException) {
        print('User not authenticated: ${e.message}');
        // Redirect to login
      } else if (e is AuthorizationException) {
        print('Access forbidden: ${e.message}');
        // Show access denied message
      } else if (e is NotFoundException) {
        print('Resource not found: ${e.message}');
        // Show not found message
      } else if (e is ValidationException) {
        print('Validation failed: ${e.message}');
        if (e.errors != null) {
          e.errors!.forEach((field, errors) {
            print('Field $field: $errors');
          });
        }
      } else if (e is NetworkException) {
        print('Network error: ${e.message}');
        // Show network error dialog
      } else if (e is ServerException) {
        print('Server error: ${e.message}');
        // Show server error message
      } else if (e is ApiException) {
        print('API error: ${e.message}');
      } else {
        print('Unexpected error: $e');
      }
    }
  }

  /// Example: Pagination handling
  Future<void> paginationExample() async {
    try {
      int page = 1;
      const limit = 20;
      List<Course> allCourses = [];

      do {
        final response = await _apiClient.getList<Course>(
          'courses',
          page: page,
          limit: limit,
          fromJson: (json) => Course.fromJson(json),
        );

        if (response.isSuccess && response.data != null) {
          allCourses.addAll(response.data!);

          // Check if there are more pages
          if (response.meta?.hasNextPage == true) {
            page++;
          } else {
            break;
          }
        } else {
          break;
        }
      } while (true);

      print('Total courses loaded: ${allCourses.length}');

    } catch (e) {
      print('Pagination error: $e');
    }
  }

  /// Example: Custom endpoint usage
  Future<void> customEndpointExample() async {
    try {
      // Using endpoint key from config
      final configResponse = await _apiClient.get<List<dynamic>>(
        'students', // This maps to ApiConfig.endpoints['students']
      );

      // Using direct endpoint path
      final directResponse = await _apiClient.get<List<dynamic>>(
        '/api/v1/custom/endpoint',
      );

      // Using endpoint with path parameters
      final paramResponse = await _apiClient.get<Map<String, dynamic>>(
        'student_detail', // Maps to '/students/{id}'
        pathParams: {'id': '12345'},
      );

      print('All requests completed successfully');

    } catch (e) {
      print('Custom endpoint error: $e');
    }
  }

  /// Example: Setting up for different environments
  void environmentSetupExample() {
    // Development environment
    _apiClient.initialize(environment: 'development');

    // Staging environment
    _apiClient.initialize(environment: 'staging');

    // Production environment (default)
    _apiClient.initialize(environment: 'production');

    // Add environment-specific headers
    if (_apiClient.toString().contains('development')) {
      _apiClient.addGlobalHeader('X-Debug-Mode', 'true');
    }
  }
}