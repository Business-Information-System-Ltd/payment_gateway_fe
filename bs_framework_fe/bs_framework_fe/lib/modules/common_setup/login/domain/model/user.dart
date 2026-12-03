
/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : user.dart
 Purpose      : User.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/

class User {
  const User({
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
}