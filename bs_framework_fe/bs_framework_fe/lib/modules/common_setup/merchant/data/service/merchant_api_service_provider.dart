
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/providers/bs_api_client_provider.dart';
import 'merchant_api_service.dart';

final merchantApiServiceProvider =
    Provider<MerchantApiService>((ref) {
  final apiClient = ref.watch(bsApiClientProvider);

  return MerchantApiService(apiClient);
});
