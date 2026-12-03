
/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : user_create_request_dto.dart
 Purpose      : User create request DTO.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/



class UserCreateRequestDto {
  const UserCreateRequestDto({
    required this.merchantId,
    required this.name,
    required this.phone,
    required this.email,
    required this.username,
    required this.password,
  });

  /// ID of the merchant this customer belongs to.
  final int merchantId;

  final String name;
  final String phone;
  final String email;
  final String username;

  /// Send this over HTTPS only. The backend should hash it before storage.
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