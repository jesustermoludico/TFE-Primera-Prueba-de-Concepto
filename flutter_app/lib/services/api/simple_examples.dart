import 'package:thinkeducation/services/api/api_library.dart';
import 'package:thinkeducation/services/api/api_models.dart';
import 'package:thinkeducation/models/student.dart';
import 'package:thinkeducation/models/course.dart';

/// Simplified examples showing how to use the ThinkEducationApi library
/// This demonstrates the simple, unified interface for all API operations
class SimpleApiExamples {
  final ThinkEducationApi api = ThinkEducationApi();

  /// Initialize the API library (call this once in main.dart)
  void initializeApi() {
    api.initialize(
      environment: 'development', // or 'staging', 'production'
      globalHeaders: {
        'X-App-Version': '1.0.0',
        'X-Platform': 'flutter',
      },
    );
  }

  /// Example 1: Simple GET request
  Future<void> getStudentsExample() async {
    try {
      final response = await api.get<List<dynamic>>(
        'students', // This maps to the endpoint in ApiConfig
        queryParams: {
          'page': 1,
          'limit': 10,
          'search': 'john',
        },
      );

      if (response.isSuccess) {
        print('✅ Students fetched successfully: ${response.data?.length} items');
      } else {
        print('❌ Failed to fetch students: ${response.message}');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 2: GET with automatic parsing
  Future<void> getStudentsWithParsingExample() async {
    try {
      final response = await api.getPaginatedList<Student>(
        'students',
        page: 1,
        limit: 20,
        search: 'active',
        filters: {'isActive': true},
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        print('✅ Parsed students: ${response.data?.length}');
        for (final student in response.data!) {
          print('👤 ${student.fullName} - ${student.email}');
        }
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 3: Simple POST request
  Future<void> createStudentExample() async {
    try {
      final response = await api.post<Map<String, dynamic>>(
        'students',
        data: {
          'firstName': 'Alice',
          'lastName': 'Johnson',
          'email': 'alice.johnson@example.com',
          'phoneNumber': '+1234567890',
          'isActive': true,
        },
      );

      if (response.isSuccess) {
        print('✅ Student created successfully: ${response.data}');
      } else {
        print('❌ Failed to create student: ${response.message}');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 4: POST with automatic parsing
  Future<void> createStudentWithParsingExample() async {
    try {
      final response = await api.createItem<Student>(
        'students',
        {
          'firstName': 'Bob',
          'lastName': 'Wilson',
          'email': 'bob.wilson@example.com',
          'phoneNumber': '+1987654321',
          'isActive': true,
        },
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        final student = response.data!;
        print('✅ Student created: ${student.fullName} (ID: ${student.id})');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 5: Simple PUT request
  Future<void> updateStudentExample() async {
    try {
      final response = await api.put<Map<String, dynamic>>(
        'student_detail', // This maps to '/students/{id}'
        pathParams: {'id': '12345'},
        data: {
          'firstName': 'Alice',
          'lastName': 'Johnson-Updated',
          'phoneNumber': '+1234567899',
        },
      );

      if (response.isSuccess) {
        print('✅ Student updated successfully');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 6: PUT with automatic parsing
  Future<void> updateStudentWithParsingExample() async {
    try {
      final response = await api.updateItem<Student>(
        'student_detail',
        '12345',
        {
          'firstName': 'Alice',
          'lastName': 'Johnson-Updated',
          'isActive': false,
        },
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        final student = response.data!;
        print('✅ Student updated: ${student.fullName}');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 7: Simple DELETE request
  Future<void> deleteStudentExample() async {
    try {
      final response = await api.delete<Map<String, dynamic>>(
        'student_detail',
        pathParams: {'id': '12345'},
      );

      if (response.isSuccess) {
        print('✅ Student deleted successfully');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 8: DELETE with helper method
  Future<void> deleteStudentHelperExample() async {
    try {
      final response = await api.deleteItem('student_detail', '12345');

      if (response.isSuccess) {
        print('✅ Student deleted successfully');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 9: File upload - Single file
  Future<void> uploadSingleFileExample() async {
    try {
      final response = await api.uploadFiles<Map<String, dynamic>>(
        'student_avatar',
        filePaths: ['/path/to/avatar.jpg'],
        fileFields: {'avatar': 'profile_picture'},
        data: {
          'studentId': '12345',
          'description': 'Student profile picture',
        },
        pathParams: {'id': '12345'},
      );

      if (response.isSuccess) {
        print('✅ File uploaded: ${response.data?['url']}');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 10: File upload - Multiple files
  Future<void> uploadMultipleFilesExample() async {
    try {
      final response = await api.uploadFiles<Map<String, dynamic>>(
        'course_materials',
        filePaths: [
          '/path/to/document.pdf',
          '/path/to/image.png',
          '/path/to/video.mp4',
        ],
        fileFields: {
          'document': 'course_document',
          'image': 'course_image',
          'video': 'course_video',
        },
        data: {
          'courseId': '67890',
          'category': 'learning_materials',
        },
      );

      if (response.isSuccess) {
        print('✅ Multiple files uploaded successfully');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 11: Authentication
  Future<void> authenticationExample() async {
    try {
      // Login
      final loginResponse = await api.login(
        'user@example.com',
        'password123',
      );

      if (loginResponse.isSuccess) {
        print('✅ Login successful!');
        print('🔑 Token automatically set and managed');

        // Now all subsequent requests will include the auth token
        final profileResponse = await api.get<Map<String, dynamic>>(
          'profile', // This will include Authorization header automatically
        );

        if (profileResponse.isSuccess) {
          print('✅ Profile loaded: ${profileResponse.data}');
        }
      }

      // Logout
      api.logout(); // Clears all authentication data
      print('✅ Logged out successfully');

    } catch (e) {
      if (e is AuthenticationException) {
        print('🚫 Authentication failed: ${e.message}');
      } else {
        print('💥 Error: $e');
      }
    }
  }

  /// Example 12: Error handling
  Future<void> errorHandlingExample() async {
    try {
      final response = await api.get<Student>(
        'student_detail',
        pathParams: {'id': 'nonexistent'},
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        print('✅ Student found: ${response.data?.fullName}');
      } else {
        print('❌ Request failed: ${response.message}');
      }

    } catch (e) {
      // The library provides specific exception types
      if (e is AuthenticationException) {
        print('🚫 Not authenticated: ${e.message}');
      } else if (e is NotFoundException) {
        print('🔍 Not found: ${e.message}');
      } else if (e is ValidationException) {
        print('⚠️ Validation error: ${e.message}');
        if (e.errors != null) {
          e.errors!.forEach((field, errors) {
            print('  • $field: $errors');
          });
        }
      } else if (e is NetworkException) {
        print('🌐 Network error: ${e.message}');
      } else {
        print('💥 Unexpected error: $e');
      }
    }
  }

  /// Example 13: Get all pages (use carefully)
  Future<void> getAllPagesExample() async {
    try {
      final response = await api.getAllPages<Course>(
        'courses',
        limit: 50, // Safety limit to prevent infinite loading
        search: 'active',
        filters: {'isActive': true},
        fromJson: (json) => Course.fromJson(json),
      );

      if (response.isSuccess) {
        print('✅ All courses loaded: ${response.data?.length}');
        for (final course in response.data!) {
          print('📚 ${course.title}');
        }
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 14: Complex request with all parameters
  Future<void> complexRequestExample() async {
    try {
      final response = await api.request<Student>(
        method: 'GET',
        endpoint: 'student_detail',
        pathParams: {'id': '12345'},
        queryParams: {
          'include': ['courses', 'grades', 'attendance'],
          'format': 'detailed',
        },
        headers: {
          'X-Custom-Header': 'special-value',
        },
        timeout: const Duration(seconds: 45),
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        print('✅ Complex request successful: ${response.data?.fullName}');
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }

  /// Example 15: Checking response metadata
  Future<void> metadataExample() async {
    try {
      final response = await api.getPaginatedList<Student>(
        'students',
        page: 1,
        limit: 10,
        fromJson: (json) => Student.fromJson(json),
      );

      if (response.isSuccess) {
        print('✅ Data loaded: ${response.data?.length} items');

        // Access metadata
        if (response.meta != null) {
          final meta = response.meta!;
          print('📊 Page: ${meta.currentPage}/${meta.totalPages}');
          print('📊 Total items: ${meta.totalItems}');
          print('📊 Has next page: ${meta.hasNextPage}');
        }

        // Access headers
        if (response.headers != null) {
          print('📋 Response headers: ${response.headers}');
        }
      }
    } catch (e) {
      print('💥 Error: $e');
    }
  }
}