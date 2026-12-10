
/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_api_service.dart
Purpose      : Merchant CRUD API calls.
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

  // CREATE
  Future<MerchantDto> createMerchant(
    MerchantRegistrationRequestDto request,
  ) async {
    final response = await _crud.create(request.toJson());
    return MerchantDto.fromJson(response);
  }

  // Keep existing registration method working
  Future<MerchantDto> registerMerchant(
    MerchantRegistrationRequestDto request,
  ) {
    return createMerchant(request);
  }

  // READ ALL
  Future<List<MerchantDto>> getMerchants() async {
    final response = await _crud.list();
    final results = response['results'];

    if (results is! List) {
      throw Exception('Invalid merchant list response.');
    }

    return results.map((item) {
      return MerchantDto.fromJson(
        Map<String, dynamic>.from(item as Map),
      );
    }).toList();
  }

  // READ ONE
  Future<MerchantDto> getMerchantById(int id) async {
    final response = await _crud.getById(id);
    return MerchantDto.fromJson(response);
  }

  // UPDATE FULL RECORD (PUT)
  Future<MerchantDto> updateMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final response = await _crud.update(id, data);
    return MerchantDto.fromJson(response);
  }

  // UPDATE PARTIAL RECORD (PATCH)
  Future<MerchantDto> patchMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final response = await _crud.patch(id, data);
    return MerchantDto.fromJson(response);
  }

  // DELETE
  Future<void> deleteMerchant(int id) async {
    await _crud.delete(id);
  }
}
