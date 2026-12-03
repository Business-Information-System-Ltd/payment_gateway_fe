/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : signup_request_dto.dart
Purpose      : Customer signup request DTO.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

class SignupRequestDto {
  const SignupRequestDto({
    required this.merchantId,
    required this.name,
    required this.phone,
    required this.email,
    required this.username,
    required this.password,
  });

  final int merchantId;
  final String name;
  final String phone;
  final String email;
  final String username;

  /// Send over HTTPS. The backend should hash it before saving.
  final String password;

  Map<String, dynamic> toJson() {
    return {
      'merchant': merchantId,
      'name': name,
      'phone': phone,
      'email': email,
      'username': username,
      'password': password,
    };
  }
}