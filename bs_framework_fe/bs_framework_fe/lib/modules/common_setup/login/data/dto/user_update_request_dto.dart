
/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : user_update_request_dto.dart
 Purpose      : User update request DTO.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/

class UserUpdateRequestDto {
  const UserUpdateRequestDto({
    this.merchantId,
    this.name,
    this.phone,
    this.email,
    this.username,
    this.password,
  });

  final int? merchantId;
  final String? name;
  final String? phone;
  final String? email;
  final String? username;

  /// Include only when changing the password.
  final String? password;

  Map<String, dynamic> toJson() {
    return {
      if (merchantId != null) 'merchant': merchantId,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (email != null) 'email': email,
      if (username != null) 'username': username,
      if (password != null && password!.isNotEmpty) 'password': password,
    };
  }
}