/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant.dart
Purpose      : Merchant domain model.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

class Merchant {
  const Merchant({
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
}