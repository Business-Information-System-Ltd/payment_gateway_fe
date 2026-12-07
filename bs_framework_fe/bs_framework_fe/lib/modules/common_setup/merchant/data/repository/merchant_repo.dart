/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_repository.dart
Purpose      : Merchant registration data access.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import '../../domain/model/merchant.dart';
import '../dto/merchant_registration_request_dto.dart';
import '../mapper/merchant_mapper.dart';
import '../service/merchant_api_service.dart';

class MerchantRepository {
  const MerchantRepository(this._apiService);

  final MerchantApiService _apiService;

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
    final request = MerchantRegistrationRequestDto(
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

    final dto = await _apiService.registerMerchant(request);
    return MerchantMapper.fromDto(dto);
  }
}