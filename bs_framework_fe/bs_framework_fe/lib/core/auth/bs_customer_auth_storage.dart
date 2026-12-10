
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CustomerAuthStorage {
  CustomerAuthStorage();

  // ============================================================
  // STORAGE KEYS
  // ============================================================

  static const String _tokenKey = 'customer_auth_token';
  static const String _customerKey = 'customer_data';

  // ============================================================
  // SAVE LOGIN DATA
  // ============================================================

  Future<void> saveLogin({
    required String token,
    required Map<String, dynamic> customer,
  }) async {
    // Validate token.
    if (token.trim().isEmpty) {
      throw Exception('Authentication token is empty.');
    }

    // Validate customer data.
    if (customer.isEmpty) {
      throw Exception('Customer data is empty.');
    }

    final prefs = await SharedPreferences.getInstance();

    // Save authentication token.
    await prefs.setString(
      _tokenKey,
      token.trim(),
    );

    // Save actual logged-in customer data.
    await prefs.setString(
      _customerKey,
      jsonEncode(customer),
    );
  }

  // ============================================================
  // GET TOKEN
  // ============================================================

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(_tokenKey);
  }

  // ============================================================
  // GET CUSTOMER DATA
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
    } catch (e) {
      return null;
    }
  }

  // ============================================================
  // CHECK LOGIN STATUS
  // ============================================================

  Future<bool> isLoggedIn() async {
    final String? token = await getToken();

    return token != null && token.trim().isNotEmpty;
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_customerKey);
  }

  // ============================================================
  // CLEAR ALL CUSTOMER AUTH DATA
  // ============================================================

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_tokenKey);
    await prefs.remove(_customerKey);
  }

  // ============================================================
  // GET CUSTOMER NAME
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
  // GET CUSTOMER EMAIL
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
  // GET CUSTOMER PHONE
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
  // GET CUSTOMER ADDRESS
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
  // GET CUSTOMER ID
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
  // GET USERNAME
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
