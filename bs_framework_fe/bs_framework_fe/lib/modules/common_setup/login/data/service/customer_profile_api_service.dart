
import 'package:dio/dio.dart';

class CustomerProfileApiService {
  CustomerProfileApiService()
      : _dio = Dio(
          BaseOptions(
            // Windows Desktop / Local Django
            baseUrl: 'http://127.0.0.1:8000',

            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),

            headers: {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        );

  final Dio _dio;

  // ==========================================
  // GET CUSTOMER PROFILE
  // ==========================================

  Future<Map<String, dynamic>> getProfile({
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/auth/me/',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final data = Map<String, dynamic>.from(
        response.data as Map,
      );

      final user = data['user'];

      if (user is Map && user['profile'] is Map) {
        return Map<String, dynamic>.from(
          user['profile'] as Map,
        );
      }

      throw Exception('Invalid customer profile response.');

    } on DioException catch (error) {
      _handleError(error);
    }
  }

  // ==========================================
  // UPDATE CUSTOMER PROFILE
  // ==========================================

  Future<Map<String, dynamic>> updateProfile({
    required String token,
    required String name,
    required String phone,
    required String address,
  }) async {
    try {
      final response = await _dio.patch(
        '/api/auth/me/',
        data: {
          'name': name.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final data = Map<String, dynamic>.from(
        response.data as Map,
      );

      if (data['success'] != true) {
        throw Exception(
          data['message'] ?? 'Profile update failed.',
        );
      }

      final user = data['user'];

      if (user is Map && user['profile'] is Map) {
        return Map<String, dynamic>.from(
          user['profile'] as Map,
        );
      }

      throw Exception('Invalid updated profile response.');

    } on DioException catch (error) {
      _handleError(error);
    }
  }

  // ==========================================
  // ERROR HANDLER
  // ==========================================

  Never _handleError(DioException error) {
    print('PROFILE API URL: ${error.requestOptions.uri}');
    print('PROFILE API METHOD: ${error.requestOptions.method}');
    print('PROFILE API STATUS: ${error.response?.statusCode}');
    print('PROFILE API RESPONSE: ${error.response?.data}');

    if (error.response?.statusCode == 401) {
      throw Exception('Login session expired. Please login again.');
    }

    if (error.response?.statusCode == 403) {
      throw Exception('You do not have permission to update profile.');
    }

    if (error.response?.statusCode == 404) {
      throw Exception(
        'Profile API not found: ${error.requestOptions.uri}',
      );
    }

    if (error.response != null) {
      throw Exception(
        'Profile API Error: ${error.response?.statusCode} '
        '${error.response?.data}',
      );
    }

    throw Exception(
      'Cannot connect to Django server. Please check Django server.',
    );
  }
}
