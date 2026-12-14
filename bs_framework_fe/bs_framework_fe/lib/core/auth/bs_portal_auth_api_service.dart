
import 'package:dio/dio.dart';

class BsPortalAuthApiService {
  BsPortalAuthApiService(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getCurrentUser(
    String token,
  ) async {
    final response = await _dio.get(
      '/api/auth/me/',
      options: Options(
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      ),
    );

    if (response.data is! Map) {
      throw Exception('Invalid auth/me response.');
    }

    return Map<String, dynamic>.from(response.data);
  }
}
