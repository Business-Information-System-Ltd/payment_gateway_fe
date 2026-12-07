/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : bs_user_menu.dart
 Purpose      : Header current user menu widget.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless
   this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is
   needed.
 - Business screens should use BizSoft reusable widgets instead of raw
   Flutter widgets.

===============================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/bs_customer_auth_provider.dart';
import '../../core/auth/bs_permission_provider.dart';
import '../../core/footer/bs_footer_message_provider.dart';

import '../../modules/common_setup/login/route/customer_login_route.dart';
class BsUserMenu extends ConsumerWidget {
  const BsUserMenu({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final user = ref.watch(bsCurrentUserProvider);

    return PopupMenuButton<String>(
      tooltip: 'User menu',
      offset: const Offset(0, 44),

      // ============================================================
      // MENU SELECTED
      // ============================================================

      onSelected: (value) {
        ref
            .read(bsFooterMessageProvider.notifier)
            .showInfo('$value selected');
      },

      // ============================================================
      // MENU ITEMS
      // ============================================================

      itemBuilder: (context) => [
        // ----------------------------------------------------------
        // CURRENT USER
        // ----------------------------------------------------------

        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.displayName,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall,
              ),

              const SizedBox(height: 2),

              Text(
                user.roles.join(', '),
                style: Theme.of(context)
                    .textTheme
                    .bodySmall,
              ),
            ],
          ),
        ),

        const PopupMenuDivider(),

        // ----------------------------------------------------------
        // PROFILE
        // ----------------------------------------------------------

        const PopupMenuItem<String>(
          value: 'Profile',
          child: Text('Profile'),
        ),

        // ----------------------------------------------------------
        // CHANGE PASSWORD
        // ----------------------------------------------------------

        const PopupMenuItem<String>(
          value: 'Change Password',
          child: Text('Change Password'),
        ),

        // ----------------------------------------------------------
        // PREFERENCES
        // ----------------------------------------------------------

        const PopupMenuItem<String>(
          value: 'Preferences',
          child: Text('Preferences'),
        ),

        const PopupMenuDivider(),

        // ----------------------------------------------------------
        // SIGN OUT
        // ----------------------------------------------------------

        PopupMenuItem<String>(
          enabled: true,
          child: TextButton(
            onPressed: () async {
              // Close the popup menu first.
              Navigator.of(context).pop();

              try {
                // --------------------------------------------------
                // CUSTOMER AUTH CONTROLLER
                // --------------------------------------------------

                final authController =
                    ref.read(customerAuthProvider);

                // --------------------------------------------------
                // LOGOUT
                // --------------------------------------------------

                await authController.logout();

                if (!context.mounted) {
                  return;
                }

                // --------------------------------------------------
                // GO BACK TO CUSTOMER LOGIN
                // --------------------------------------------------

                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        const CustomerLoginRoute(),
                  ),
                  (route) => false,
                );
              } catch (e) {
                if (!context.mounted) {
                  return;
                }

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Logout failed: ${e.toString()}',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },

            child: const Text(
              'Sign out',
            ),
          ),
        ),
      ],

      // ============================================================
      // USER MENU BUTTON
      // ============================================================

      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ------------------------------------------------------
            // USER AVATAR
            // ------------------------------------------------------

            const CircleAvatar(
              radius: 13,
              child: Icon(
                Icons.person_outline,
                size: 17,
              ),
            ),

            const SizedBox(width: 8),

            // ------------------------------------------------------
            // USER NAME
            // ------------------------------------------------------

            ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 150,
              ),
              child: Text(
                user.displayName,
                overflow: TextOverflow.ellipsis,
              ),
            ),

            const SizedBox(width: 2),

            // ------------------------------------------------------
            // DROPDOWN ICON
            // ------------------------------------------------------

            const Icon(
              Icons.keyboard_arrow_down,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}