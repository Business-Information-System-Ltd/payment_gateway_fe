
/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_repo.dart
Purpose      : Merchant CRUD repository.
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

  // CREATE: Register Merchant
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

  // READ: Get All Merchants
  Future<List<Merchant>> getMerchants() async {
    final dtos = await _apiService.getMerchants();

    return dtos
        .map((dto) => MerchantMapper.fromDto(dto))
        .toList();
  }

  // READ: Get Merchant By ID
  Future<Merchant> getMerchantById(int id) async {
    final dto = await _apiService.getMerchantById(id);

    return MerchantMapper.fromDto(dto);
  }

  // UPDATE: Full Merchant Update (PUT)
  Future<Merchant> updateMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final dto = await _apiService.updateMerchant(
      id: id,
      data: data,
    );

    return MerchantMapper.fromDto(dto);
  }

  // UPDATE: Partial Merchant Update (PATCH)
  Future<Merchant> patchMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final dto = await _apiService.patchMerchant(
      id: id,
      data: data,
    );

    return MerchantMapper.fromDto(dto);
  }

  // DELETE: Delete Merchant
  Future<void> deleteMerchant(int id) async {
    await _apiService.deleteMerchant(id);
  }
}
