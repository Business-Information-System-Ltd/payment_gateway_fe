/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_mapper.dart
Purpose      : Maps Merchant DTOs to domain models.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import '../../domain/model/merchant.dart';
import '../dto/merchant_dto.dart';

class MerchantMapper {
  const MerchantMapper._();

  static Merchant fromDto(MerchantDto dto) {
    return Merchant(
      id: dto.id,
      gateway: dto.gateway,
      shopName: dto.shopName,
      ownerName: dto.ownerName,
      businessName: dto.businessName,
      email: dto.email,
      address: dto.address,
      phone: dto.phone,
      companyRegistrationNo: dto.companyRegistrationNo,
      status: dto.status,
      createdAt: dto.createdAt,
    );
  }
}