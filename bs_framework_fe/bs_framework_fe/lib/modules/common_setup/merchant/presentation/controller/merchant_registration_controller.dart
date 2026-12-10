
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/merchant_repository_provider.dart';
import '../../domain/model/merchant.dart';

class MerchantRegistrationController {
  MerchantRegistrationController(this._ref);

  final Ref _ref;

  Future<Merchant> registerMerchant({
    required int gatewayId,
    required String shopName,
    required String ownerName,
    required String businessName,
    required String email,
    required String address,
    required String phone,
    required String companyRegistrationNo,
    required String password,
  }) async {
    final repository = _ref.read(merchantRepositoryProvider);

    return repository.registerMerchant(
      gatewayId: gatewayId,
      shopName: shopName,
      ownerName: ownerName,
      businessName: businessName,
      email: email,
      address: address,
      phone: phone,
      companyRegistrationNo: companyRegistrationNo,
      password: password,
    );
  }

  Future<List<Merchant>> getMerchants() async {
    final repository = _ref.read(merchantRepositoryProvider);
    return repository.getMerchants();
  }

  Future<Merchant> getMerchantById(int id) async {
    final repository = _ref.read(merchantRepositoryProvider);
    return repository.getMerchantById(id);
  }

  Future<Merchant> updateMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final repository = _ref.read(merchantRepositoryProvider);

    return repository.updateMerchant(
      id: id,
      data: data,
    );
  }

  Future<Merchant> patchMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final repository = _ref.read(merchantRepositoryProvider);

    return repository.patchMerchant(
      id: id,
      data: data,
    );
  }

  Future<void> deleteMerchant(int id) async {
    final repository = _ref.read(merchantRepositoryProvider);
    await repository.deleteMerchant(id);
  }
}

final merchantRegistrationControllerProvider =
    Provider<MerchantRegistrationController>((ref) {
  return MerchantRegistrationController(ref);
});
