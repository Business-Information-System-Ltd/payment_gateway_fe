/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_dto.dart
Purpose      : Merchant response DTO.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

class MerchantDto {
  const MerchantDto({
    required this.id,
    required this.gateway,
    required this.shopName,
    required this.ownerName,
    required this.businessName,
    required this.email,
    required this.address,
    required this.phone,
    required this.companyRegistrationNo,
    required this.status,
    this.createdAt,
  });

  final int id;
  final int gateway;
  final String shopName;
  final String ownerName;
  final String businessName;
  final String email;
  final String address;
  final String phone;
  final String companyRegistrationNo;
  final String status;
  final DateTime? createdAt;

  static int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  factory MerchantDto.fromJson(Map<String, dynamic> json) {
    return MerchantDto(
      id: _parseInt(json['id']) ?? 0,
      gateway: _parseInt(json['gateway']) ?? 0,
      shopName: json['shop_name']?.toString() ?? '',
      ownerName: json['owner_name']?.toString() ?? '',
      businessName: json['business_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      companyRegistrationNo:
          json['company_registration_no']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      createdAt: _parseDateTime(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'gateway': gateway,
      'shop_name': shopName,
      'owner_name': ownerName,
      'business_name': businessName,
      'email': email,
      'address': address,
      'phone': phone,
      'company_registration_no': companyRegistrationNo,
      'status': status,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}