
/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : user_dto.dart
 Purpose      : User DTO.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/

class UserDto {
  const UserDto({
    required this.id,
    required this.merchant,
    required this.name,
    required this.phone,
    required this.email,
    required this.username,
    this.createdAt,
  });

  final int id;
  final int merchant;
  final String name;
  final String phone;
  final String email;
  final String username;
  final DateTime? createdAt;

  static int? _int(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    return int.tryParse(value.toString());
  }

  static DateTime? _date(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: _int(json['id']) ?? 0,
      merchant: _int(json['merchant']) ?? 0,
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      createdAt: _date(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'merchant': merchant,
      'name': name,
      'phone': phone,
      'email': email,
      'username': username,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}