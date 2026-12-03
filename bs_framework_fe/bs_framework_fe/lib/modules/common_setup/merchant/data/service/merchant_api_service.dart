/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_api_service.dart
Purpose      : Merchant endpoint calls.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import '../../../../../core/api/bs_api_client.dart';
import '../../../../../core/api/bs_crud_api_service.dart';

import '../dto/merchant_dto.dart';
import '../dto/merchant_registration_request_dto.dart';

class MerchantApiService {
  MerchantApiService(BsApiClient client)
      : _crud = BsCrudApiService(
          client: client,
          basePath: '/api/merchants/',
        );

  final BsCrudApiService _crud;

  Future<MerchantDto> registerMerchant(
    MerchantRegistrationRequestDto request,
  ) async {
    final response = await _crud.create(request.toJson());
    return MerchantDto.fromJson(response);
  }

  Future<MerchantDto> getMerchantById(int id) async {
    final response = await _crud.getById(id);
    return MerchantDto.fromJson(response);
  }
}