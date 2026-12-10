
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../service/merchant_api_service_provider.dart';
import 'merchant_repo.dart';

final merchantRepositoryProvider =
    Provider<MerchantRepository>((ref) {
  final apiService = ref.watch(merchantApiServiceProvider);

  return MerchantRepository(apiService);
});
