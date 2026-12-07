
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class CustomerAuthApiService {
  CustomerAuthApiService({
    Dio? dio,
  }) : _dio = dio ?? Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),
            sendTimeout: const Duration(seconds: 15),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        );

  final Dio _dio;

  // Backend Base URL
  //
  // Flutter Web / Windows Desktop:
  // http://127.0.0.1:8000
  //
  // Android Emulator:
  // http://10.0.2.2:8000
  //
  // Physical Android Phone:
  // http://YOUR_PC_IP_ADDRESS:8000

  static const String baseUrl = 'http://127.0.0.1:8000';

  // --------------------------------------------------
  // CUSTOMER LOGIN
  // --------------------------------------------------

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/api/customer/login/',
        data: {
          'email': email.trim(),
          'password': password,
        },
      );

      debugPrint('LOGIN SUCCESS: ${response.statusCode}');
      debugPrint('LOGIN RESPONSE: ${response.data}');

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      _printDioError('LOGIN', e);
      throw Exception(_handleDioError(e));
    } catch (e) {
      debugPrint('LOGIN UNKNOWN ERROR: $e');
      throw Exception('An unexpected login error occurred.');
    }
  }

  // --------------------------------------------------
  // CUSTOMER SIGNUP
  // --------------------------------------------------

  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '$baseUrl/api/customer/signup/',
        data: {
          'name': name.trim(),
          'email': email.trim(),
          'phone': phone.trim(),
          'address': address.trim(),
          'password': password,
          'confirm_password': password,
        },
      );

      debugPrint('SIGNUP SUCCESS: ${response.statusCode}');
      debugPrint('SIGNUP RESPONSE: ${response.data}');

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      _printDioError('SIGNUP', e);
      throw Exception(_handleDioError(e));
    } catch (e) {
      debugPrint('SIGNUP UNKNOWN ERROR: $e');
      throw Exception('An unexpected signup error occurred.');
    }
  }

  // --------------------------------------------------
  // DEBUG ERROR DETAILS
  // --------------------------------------------------

  void _printDioError(String operation, DioException error) {
    debugPrint('========== $operation ERROR ==========');
    debugPrint('DIO ERROR TYPE: ${error.type}');
    debugPrint('DIO ERROR MESSAGE: ${error.message}');
    debugPrint('HTTP STATUS: ${error.response?.statusCode}');
    debugPrint('SERVER RESPONSE: ${error.response?.data}');
    debugPrint('REQUEST URL: ${error.requestOptions.uri}');
    debugPrint('======================================');
  }

  // --------------------------------------------------
  // HANDLE API ERRORS
  // --------------------------------------------------

  String _handleDioError(DioException error) {
  // No HTTP response
  if (error.response == null) {
    if (error.type == DioExceptionType.connectionTimeout) {
      return 'Connection timeout. Please check the server.';
    } else if (error.type == DioExceptionType.sendTimeout) {
      return 'Sending request timed out.';
    } else if (error.type == DioExceptionType.receiveTimeout) {
      return 'Server response timed out.';
    } else if (error.type == DioExceptionType.connectionError) {
      return 'Cannot connect to the server. Check the backend URL and server.';
    } else if (error.type == DioExceptionType.cancel) {
      return 'Request was cancelled.';
    } else if (error.type == DioExceptionType.badCertificate) {
      return 'Server certificate error.';
    } else {
      return error.message ?? 'Network error occurred.';
    }
  }

  // Django HTTP response
  final data = error.response?.data;

  if (data is Map) {
    final messages = <String>[];

    data.forEach((key, value) {
      if (value is List) {
        messages.add('$key: ${value.join(', ')}');
      } else {
        messages.add('$key: $value');
      }
    });

    if (messages.isNotEmpty) {
      return messages.join('\n');
    }
  }

  if (data is String && data.isNotEmpty) {
    return data;
  }

  return 'Request failed. HTTP ${error.response?.statusCode}';
  }
}