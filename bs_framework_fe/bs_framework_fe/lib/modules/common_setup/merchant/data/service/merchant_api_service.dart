import 'dart:convert';

import 'package:http/http.dart' as http;

import '../dto/merchant_dto.dart';
import '../dto/merchant_registration_request_dto.dart';

class MerchantApiService {
  MerchantApiService({required this.baseUrl});

  /// Example:
  /// Android emulator: http://10.0.2.2:8000
  /// iOS simulator / same computer: http://127.0.0.1:8000
  final String baseUrl;

  static const String _endpoint = '/api/merchants/';

  Uri _merchantUrl([String path = '']) {
    final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
    return Uri.parse('$normalizedBaseUrl$_endpoint$path');
  }

  Map<String, String> get _headers => const {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  List<dynamic> _listFromResponse(dynamic decoded) {
    if (decoded is List) return decoded;

    if (decoded is Map && decoded['results'] is List) {
      return decoded['results'] as List<dynamic>;
    }

    if (decoded is Map && decoded['data'] is List) {
      return decoded['data'] as List<dynamic>;
    }

    throw const FormatException('Unexpected merchant list response.');
  }

  MerchantDto _merchantFromResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map) {
      throw const FormatException('Unexpected merchant response.');
    }

    return MerchantDto.fromJson(Map<String, dynamic>.from(decoded));
  }

  /// POST /api/merchants/login/
  ///
  /// Django should verify the password and return a JSON object on success.
  /// For example: {"merchant": {...}, "token": "..."}
  Future<Map<String, dynamic>> loginMerchant({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      _merchantUrl('login/'),
      headers: _headers,
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }

      throw const FormatException('Unexpected merchant login response.');
    }

    throw Exception(
      'Merchant login failed: ${response.statusCode} ${response.body}',
    );
  }

  // GET /api/merchants/
  Future<List<MerchantDto>> fetchMerchants() async {
    final response = await http.get(_merchantUrl(), headers: _headers);

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      return _listFromResponse(decoded)
          .map(
            (item) =>
                MerchantDto.fromJson(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    }

    throw Exception(
      'Failed to load merchants: '
      '${response.statusCode} ${response.body}',
    );
  }

  // GET /api/merchants/{id}/
  Future<MerchantDto> fetchMerchantById(int merchantId) async {
    final response = await http.get(
      _merchantUrl('$merchantId/'),
      headers: _headers,
    );

    if (response.statusCode == 200) {
      return _merchantFromResponse(response);
    }

    throw Exception(
      'Failed to load merchant: '
      '${response.statusCode} ${response.body}',
    );
  }

  Future<Map<String, dynamic>> fetchMerchantProfile(int merchantId) async {
    final response = await http.get(
      _merchantUrl('$merchantId/'),
      headers: _headers,
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to refresh merchant: ${response.statusCode} ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map) {
      throw const FormatException('Unexpected merchant response.');
    }

    return Map<String, dynamic>.from(decoded);
  }

  // POST /api/merchants/
  Future<MerchantDto> createMerchant(
    MerchantRegistrationRequestDto merchant,
  ) async {
    final response = await http.post(
      _merchantUrl(),
      headers: _headers,
      body: jsonEncode(merchant.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return _merchantFromResponse(response);
    }

    throw Exception(
      'Failed to create merchant: '
      '${response.statusCode} ${response.body}',
    );
  }

  // PATCH /api/merchants/{id}/
  Future<MerchantDto> updateMerchant({
    required int merchantId,
    required Map<String, dynamic> data,
  }) async {
    final response = await http.patch(
      _merchantUrl('$merchantId/'),
      headers: _headers,
      body: jsonEncode(data),
    );

    if (response.statusCode == 200) {
      return _merchantFromResponse(response);
    }

    throw Exception(
      'Failed to update merchant: '
      '${response.statusCode} ${response.body}',
    );
  }

  // DELETE /api/merchants/{id}/
  Future<void> deleteMerchant(int merchantId) async {
    final response = await http.delete(
      _merchantUrl('$merchantId/'),
      headers: _headers,
    );

    if (response.statusCode == 200 ||
        response.statusCode == 202 ||
        response.statusCode == 204) {
      return;
    }

    throw Exception(
      'Failed to delete merchant: '
      '${response.statusCode} ${response.body}',
    );
  }
  Future<List<Map<String, dynamic>>> fetchCustomerOrders({
  required String token,
}) async {
  final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  final url = Uri.parse('$normalizedBaseUrl/api/orders/');

  final response = await http.get(
    url,
    headers: {
      ..._headers,
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode != 200) {
    throw Exception(
      'Failed to load orders: ${response.statusCode} ${response.body}',
    );
  }

  final decoded = jsonDecode(response.body);
  final List<dynamic> orders;

  if (decoded is List) {
    orders = decoded;
  } else if (decoded is Map && decoded['results'] is List) {
    orders = decoded['results'] as List<dynamic>;
  } else if (decoded is Map && decoded['data'] is List) {
    orders = decoded['data'] as List<dynamic>;
  } else {
    throw const FormatException('Unexpected orders response.');
  }

  return orders
      .map((order) => Map<String, dynamic>.from(order as Map))
      .toList();
}

Future<List<Map<String, dynamic>>> fetchSettlements({
  required String token,
}) async {
  final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  final url = Uri.parse('$normalizedBaseUrl/api/settlements/');

  final response = await http.get(
    url,
    headers: {
      ..._headers,
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode != 200) {
    throw Exception(
      'Failed to load settlements: '
      '${response.statusCode} ${response.body}',
    );
  }

  final decoded = jsonDecode(response.body);
  final List<dynamic> settlements;

  if (decoded is List) {
    settlements = decoded;
  } else if (decoded is Map && decoded['results'] is List) {
    settlements = decoded['results'] as List<dynamic>;
  } else if (decoded is Map && decoded['data'] is List) {
    settlements = decoded['data'] as List<dynamic>;
  } else {
    throw const FormatException('Unexpected settlements response.');
  }

  return settlements
      .map((item) => Map<String, dynamic>.from(item as Map))
      .toList();
}

Future<List<Map<String, dynamic>>> fetchProducts({
  required String token,
}) async {
  final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  final response = await http.get(
    Uri.parse('$normalizedBaseUrl/api/products/'),
    headers: {
      ..._headers,
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode != 200) {
    throw Exception(
      'Failed to load products: ${response.statusCode} ${response.body}',
    );
  }

  final decoded = jsonDecode(response.body);
  final List<dynamic> products;

  if (decoded is List) {
    products = decoded;
  } else if (decoded is Map && decoded['results'] is List) {
    products = decoded['results'] as List<dynamic>;
  } else if (decoded is Map && decoded['data'] is List) {
    products = decoded['data'] as List<dynamic>;
  } else {
    throw const FormatException('Unexpected products response.');
  }

  return products
      .whereType<Map>()
      .map((product) => Map<String, dynamic>.from(product))
      .toList();
}
Future<Map<String, dynamic>> createProduct({
  required String token,
  required Map<String, dynamic> data,
}) async {
  final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  final response = await http.post(
    Uri.parse('$normalizedBaseUrl/api/products/'),
    headers: {
      ..._headers,
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode(data),
  );

  if (response.statusCode == 200 || response.statusCode == 201) {
    final decoded = jsonDecode(response.body);
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    throw const FormatException('Unexpected product response.');
  }

  throw Exception(
    'Failed to create product: ${response.statusCode} ${response.body}',
  );
}

Future<Map<String, dynamic>> updateProduct({
  required String token,
  required int productId,
  required Map<String, dynamic> data,
}) async {
  final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  final response = await http.patch(
    Uri.parse('$normalizedBaseUrl/api/products/$productId/'),
    headers: {
      ..._headers,
      'Authorization': 'Bearer $token',
    },
    body: jsonEncode(data),
  );

  if (response.statusCode == 200) {
    final decoded = jsonDecode(response.body);
    if (decoded is Map) return Map<String, dynamic>.from(decoded);
    throw const FormatException('Unexpected product response.');
  }

  throw Exception(
    'Failed to update product: ${response.statusCode} ${response.body}',
  );
}

Future<void> deleteProduct({
  required String token,
  required int productId,
}) async {
  final normalizedBaseUrl = baseUrl.replaceFirst(RegExp(r'/+$'), '');
  final response = await http.delete(
    Uri.parse('$normalizedBaseUrl/api/products/$productId/'),
    headers: {
      ..._headers,
      'Authorization': 'Bearer $token',
    },
  );

  if (response.statusCode == 200 ||
      response.statusCode == 202 ||
      response.statusCode == 204) {
    return;
  }

  throw Exception(
    'Failed to delete product: ${response.statusCode} ${response.body}',
  );
}
}
