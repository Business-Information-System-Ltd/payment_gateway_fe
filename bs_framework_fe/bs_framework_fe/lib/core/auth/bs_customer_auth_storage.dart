import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CustomerAuthStorage {
  CustomerAuthStorage();

  // ============================================================
  // Storage Keys
  // ============================================================

  static const String _tokenKey = 'customer_auth_token';
  static const String _customerKey = 'customer_data';

  // ============================================================
  // Save Login Data
  // ============================================================

  Future<void> saveLogin({
    required String token,
    required Map<String, dynamic> customer,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _tokenKey,
      token,
    );

    await prefs.setString(
      _customerKey,
      jsonEncode(customer),
    );
  }

  // ============================================================
  // Get Token
  // ============================================================

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_tokenKey);
  }

  // ============================================================
  // Get Customer Data
  // ============================================================

  Future<Map<String, dynamic>?> getCustomer() async {
    final prefs = await SharedPreferences.getInstance();

    final String? value = prefs.getString(_customerKey);

    if (value == null || value.isEmpty) {
      return null;
    }

    try {
      final dynamic decoded = jsonDecode(value);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  // ============================================================
  // Check Login Status
  // ============================================================

  Future<bool> isLoggedIn() async {
    final String? token = await getToken();

    return token != null && token.trim().isNotEmpty;
  }

  // ============================================================
  // Logout
  // ============================================================

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_customerKey);
  }

  // ============================================================
  // Clear All Customer Auth Data
  // ============================================================

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_customerKey);
  }

  // ============================================================
  // Get Customer Name
  // ============================================================

  Future<String?> getCustomerName() async {
    final customer = await getCustomer();

    if (customer == null) {
      return null;
    }

    final name = customer['name'];

    if (name == null) {
      return null;
    }

    return name.toString();
  }

  // ============================================================
  // Get Customer Email
  // ============================================================

  Future<String?> getCustomerEmail() async {
    final customer = await getCustomer();

    if (customer == null) {
      return null;
    }

    final email = customer['email'];

    if (email == null) {
      return null;
    }

    return email.toString();
  }

  // ============================================================
  // Get Customer Phone
  // ============================================================

  Future<String?> getCustomerPhone() async {
    final customer = await getCustomer();

    if (customer == null) {
      return null;
    }

    final phone = customer['phone'];

    if (phone == null) {
      return null;
    }

    return phone.toString();
  }

  // ============================================================
  // Get Customer Address
  // ============================================================

  Future<String?> getCustomerAddress() async {
    final customer = await getCustomer();

    if (customer == null) {
      return null;
    }

    final address = customer['address'];

    if (address == null) {
      return null;
    }

    return address.toString();
  }

  // ============================================================
  // Get Customer ID
  // ============================================================

  Future<int?> getCustomerId() async {
    final customer = await getCustomer();

    if (customer == null) {
      return null;
    }

    final id = customer['id'];

    if (id == null) {
      return null;
    }

    if (id is int) {
      return id;
    }

    return int.tryParse(id.toString());
  }

  // ============================================================
  // Get Username
  // ============================================================

  Future<String?> getUsername() async {
    final customer = await getCustomer();

    if (customer == null) {
      return null;
    }

    final username = customer['username'];

    if (username == null) {
      return null;
    }

    return username.toString();
  }
}