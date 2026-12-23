
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AdminApiService {
  // Django backend URL
  // Change this if your backend uses another address.
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static const String tokenKey = 'gateway_admin_token';

  // Get saved token
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  // Save token
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  // Remove token
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }

  // Headers for protected API requests
  Future<Map<String, String>> getHeaders() async {
    final token = await getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ADMIN LOGIN
  Future<Map<String, dynamic>> adminLogin({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/gateway-admins/login/');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode({
          'email': email,
          'password': password,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final token = data['token'];

        if (token != null) {
          await saveToken(token.toString());
        }

        return {
          'success': true,
          'message': data['message'] ?? 'Login successful',
          'token': token,
          'user': data['user'],
        };
      }

      return {
        'success': false,
        'message': data['detail'] ??
            data['message'] ??
            data.toString(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // GET LOGGED-IN ADMIN PROFILE
  Future<Map<String, dynamic>> getAdminProfile() async {
    final url = Uri.parse('$baseUrl/gateway-admins/me/');

    try {
      final response = await http.get(
        url,
        headers: await getHeaders(),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'user': data,
        };
      }

      return {
        'success': false,
        'message': data['detail'] ?? data.toString(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }

  // GET ALL GATEWAY ADMINS
  Future<Map<String, dynamic>> getAdmins() async {
    final url = Uri.parse('$baseUrl/gateway-admins/');

    try {
      final response = await http.get(
        url,
        headers: await getHeaders(),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          'success': true,
          'admins': data,
        };
      }

      return {
        'success': false,
        'message': data['detail'] ?? data.toString(),
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Connection error: $e',
      };
    }
  }
}
