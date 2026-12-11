import '../../domain/model/merchant.dart';
import '../dto/merchant_registration_request_dto.dart';
import '../mapper/merchant_mapper.dart';
import '../service/merchant_api_service.dart';

class MerchantRepository {
  const MerchantRepository(this._apiService);

  final MerchantApiService _apiService;

  Future<List<Merchant>> getMerchants({
    int? gatewayId,
    String? status,
    String? search,
  }) async {
    // The current MerchantApiService.fetchMerchants() has no filter parameters.
    // Add them to that service if you need filtering.
    final dtos = await _apiService.fetchMerchants();
    return dtos.map(MerchantMapper.fromDto).toList();
  }

  Future<Merchant> getMerchantById(int id) async {
    final dto = await _apiService.fetchMerchantById(id);
    return MerchantMapper.fromDto(dto);
  }

  Future<Merchant> createMerchant({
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

    final dto = await _apiService.createMerchant(request);
    return MerchantMapper.fromDto(dto);
  }

  Future<Merchant> updateMerchant({
    required int id,
    required Map<String, dynamic> data,
  }) async {
    final dto = await _apiService.updateMerchant(
      merchantId: id,
      data: data,
    );
    return MerchantMapper.fromDto(dto);
  }

  Future<void> deleteMerchant(int id) {
    return _apiService.deleteMerchant(id);
  }
}
