
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/bs_dio_provider.dart';
import 'bs_portal_auth_storage.dart';
import 'bs_portal_auth_api_service.dart';

final bsPortalAuthStorageProvider =
    Provider<BsPortalAuthStorage>((ref) {
  return BsPortalAuthStorage();
});

final bsPortalAuthApiServiceProvider =
    Provider<BsPortalAuthApiService>((ref) {
  return BsPortalAuthApiService(
    ref.watch(bsDioProvider),
  );
});

final bsPortalMeProvider =
    FutureProvider<Map<String, dynamic>>((ref) async {
  final storage = ref.watch(bsPortalAuthStorageProvider);
  final api = ref.watch(bsPortalAuthApiServiceProvider);

  final token = await storage.getToken();

  if (token == null || token.isEmpty) {
    throw Exception('User is not logged in.');
  }

  return api.getCurrentUser(token);
});
