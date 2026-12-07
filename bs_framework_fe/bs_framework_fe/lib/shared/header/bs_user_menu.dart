/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : bs_user_menu.dart
Purpose      : Header current user menu widget.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/bs_permission_provider.dart';
import '../../core/footer/bs_footer_message_provider.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/login/presentation/page/login_page.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_registration_controller.dart';

class BsUserMenu extends ConsumerWidget {
  const BsUserMenu({super.key});


  void _handleSelection(
    BuildContext context,
    WidgetRef ref,
    String value,
  ) {
    if (value == 'Sign out') {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(
         builder: (_) => const LoginPage(),
        ),
        (route) => false,
      );
      return;
    }

    ref
        .read(bsFooterMessageProvider.notifier)
        .showInfo('$value selected');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(bsCurrentUserProvider);
    final theme = Theme.of(context);

    return PopupMenuButton<String>(
      tooltip: 'User menu',
      offset: const Offset(0, 44),
      onSelected: (value) => _handleSelection(context, ref, value),
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(user.displayName, style: theme.textTheme.titleSmall),
              Text(user.roles.join(', '), style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'Profile',
          child: Text('Profile'),
        ),
        const PopupMenuItem<String>(
          value: 'Change Password',
          child: Text('Change Password'),
        ),
        const PopupMenuItem<String>(
          value: 'Preferences',
          child: Text('Preferences'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem<String>(
          value: 'Sign out',
          child: Row(
            children: [
              Icon(Icons.logout),
              SizedBox(width: 12),
              Text('Sign out'),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 13,
              child: Icon(Icons.person_outline, size: 17),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                user.displayName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }
}