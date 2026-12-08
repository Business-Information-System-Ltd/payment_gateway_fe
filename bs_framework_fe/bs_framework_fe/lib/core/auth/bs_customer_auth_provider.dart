
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../api/bs_customer_auth_api_service.dart';
import 'bs_customer_auth_storage.dart';

final customerAuthApiServiceProvider =
    Provider<CustomerAuthApiService>(
  (ref) {
    return CustomerAuthApiService();
  },
);

final customerAuthStorageProvider =
    Provider<CustomerAuthStorage>(
  (ref) {
    return CustomerAuthStorage();
  },
);

final customerAuthProvider =
    Provider<CustomerAuthController>(
  (ref) {
    return CustomerAuthController(
      apiService:
          ref.read(
            customerAuthApiServiceProvider,
          ),
      storage:
          ref.read(
            customerAuthStorageProvider,
          ),
    );
  },
);

class CustomerAuthController {

  CustomerAuthController({
    required this.apiService,
    required this.storage,
  });

  final CustomerAuthApiService apiService;

  final CustomerAuthStorage storage;

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {

    final response =
        await apiService.login(
      email: email,
      password: password,
    );

    final token =
        response['token'];

    final customer =
        Map<String, dynamic>.from(
      response['customer'],
    );

    await storage.saveLogin(
      token: token,
      customer: customer,
    );

    return response;
  }

  Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {

    final response =
        await apiService.signup(
      name: name,
      email: email,
      phone: phone,
      address: address,
      password: password,
    );

    final token =
        response['token'];

    final customer =
        Map<String, dynamic>.from(
      response['customer'],
    );

    await storage.saveLogin(
      token: token,
      customer: customer,
    );

    return response;
  }

  Future<void> logout() async {

    await storage.logout();
  }

  Future<bool> isLoggedIn() async {

    return storage.isLoggedIn();
  }

  Future<Map<String, dynamic>?> getCustomer() async {

    return storage.getCustomer();
  }
}

final customerProfileProvider =
    FutureProvider<Map<String, dynamic>?>((ref) async {
  final storage = ref.watch(customerAuthStorageProvider);

  return storage.getCustomer();
});