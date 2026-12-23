
import 'package:dio/dio.dart';

class CustomerProductApiService {
  CustomerProductApiService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'http://127.0.0.1:8000',
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Accept': 'application/json',
            },
          ),
        );

  final Dio _dio;

  Future<List<Map<String, dynamic>>> fetchProducts({
    required String token,
  }) async {
    try {
      final response = await _dio.get(
        '/api/products/',
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final data = response.data;

      // Django REST Framework pagination
      if (data is Map && data['results'] is List) {
        return (data['results'] as List)
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      // Wrapped API response
      if (data is Map && data['data'] is List) {
        return (data['data'] as List)
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      // Normal list response
      if (data is List) {
        return data
            .whereType<Map>()
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      }

      throw Exception(
        'Unexpected Product API response format.',
      );
    } on DioException catch (error) {
      if (error.response?.statusCode == 401) {
        throw Exception(
          'Login session expired. Please log in again.',
        );
      }

      if (error.response?.statusCode == 403) {
        throw Exception(
          'You do not have permission to view products.',
        );
      }

      if (error.response != null) {
        throw Exception(
          'Product API Error: ${error.response?.statusCode} '
          '${error.response?.data}',
        );
      }

      throw Exception(
        'Cannot connect to Django server. '
        'Please check whether Django is running.',
      );
    }
  }
}
