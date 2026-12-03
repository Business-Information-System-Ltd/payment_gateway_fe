/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_registration_request_dto.dart
Purpose      : Merchant registration request DTO.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

class MerchantRegistrationRequestDto {
  const MerchantRegistrationRequestDto({
    required this.gatewayId,
    required this.shopName,
    required this.ownerName,
    required this.businessName,
    required this.email,
    required this.address,
    required this.phone,
    required this.companyRegistrationNo,
    required this.password,
  });

  final int gatewayId;
  final String shopName;
  final String ownerName;
  final String businessName;
  final String email;
  final String address;
  final String phone;
  final String companyRegistrationNo;

  /// Send over HTTPS; the backend should hash it before storing.
  final String password;

  Map<String, dynamic> toJson() {
    return {
      'gateway': gatewayId,
      'shop_name': shopName,
      'owner_name': ownerName,
      'business_name': businessName,
      'email': email,
      'address': address,
      'phone': phone,
      'company_registration_no': companyRegistrationNo,
      'password': password,
    };
  }
}