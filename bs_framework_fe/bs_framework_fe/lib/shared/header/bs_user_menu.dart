
/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : bs_user_menu.dart
Purpose      : Header current customer menu widget.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

Notes:
- Displays the currently authenticated customer.
- Customer information comes from Customer Auth Storage.
- Does not use mock user information.
- Displays the first letter of customer name inside CircleAvatar.
- Supports customer logout.

===============================================================================
*/

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/bs_customer_auth_provider.dart';
import '../../core/footer/bs_footer_message_provider.dart';

class BsUserMenu extends ConsumerWidget {
  const BsUserMenu({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    // ============================================================
    // CURRENT LOGGED-IN CUSTOMER
    // ============================================================

    final customerAsync = ref.watch(customerProfileProvider);

    return customerAsync.when(
      // ==========================================================
      // LOADING
      // ==========================================================

      loading: () {
        return const Padding(
          padding: EdgeInsets.symmetric(horizontal: 8),
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
            ),
          ),
        );
      },

      // ==========================================================
      // ERROR
      // ==========================================================

      error: (error, stackTrace) {
        return const Text('Guest');
      },

      // ==========================================================
      // DATA
      // ==========================================================

      data: (customer) {
        if (customer == null) {
          return const SizedBox.shrink();
        }

        // --------------------------------------------------------
        // CUSTOMER INFORMATION
        // --------------------------------------------------------

        final String customerName =
            customer['name']?.toString().trim().isNotEmpty == true
                ? customer['name'].toString().trim()
                : 'Customer';

        final String customerEmail =
            customer['email']?.toString() ?? '';

        final String customerPhone =
            customer['phone']?.toString() ?? '';

        // --------------------------------------------------------
        // CUSTOMER AVATAR FIRST LETTER
        // --------------------------------------------------------

        final String avatarLetter =
            customerName.isNotEmpty
                ? customerName[0].toUpperCase()
                : '?';

        return PopupMenuButton<String>(
          tooltip: 'User menu',
          offset: const Offset(0, 44),

          // ======================================================
          // MENU SELECTED
          // ======================================================

          onSelected: (value) {
            ref
                .read(bsFooterMessageProvider.notifier)
                .showInfo('$value selected');

            if (value == 'Profile') {
              context.go('/customer/profile');
              

              // TODO: Navigate to customer profile page.
              // context.go('/profile');
            }

            if (value == 'Change Password') {
              // TODO: Navigate to change password page.
            }

            if (value == 'Preferences') {
              // TODO: Navigate to preferences page.
            }
          },

          // ======================================================
          // MENU ITEMS
          // ======================================================

          itemBuilder: (context) => [

            // ----------------------------------------------------
            // CURRENT CUSTOMER INFORMATION
            // ----------------------------------------------------

            PopupMenuItem<String>(
              enabled: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    customerName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall,
                  ),

                  const SizedBox(height: 4),

                  Text(
                    customerEmail,
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall,
                  ),

                  if (customerPhone.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      customerPhone,
                      style: Theme.of(context)
                          .textTheme
                          .bodySmall,
                    ),
                  ],
                ],
              ),
            ),

            const PopupMenuDivider(),

            // ----------------------------------------------------
            // PROFILE
            // ----------------------------------------------------

            const PopupMenuItem<String>(
              value: 'Profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline, size: 20),
                  SizedBox(width: 10),
                  Text('Profile'),
                ],
              ),
            ),

            // ----------------------------------------------------
            // CHANGE PASSWORD
            // ----------------------------------------------------

            const PopupMenuItem<String>(
              value: 'Change Password',
              child: Row(
                children: [
                  Icon(Icons.lock_outline, size: 20),
                  SizedBox(width: 10),
                  Text('Change Password'),
                ],
              ),
            ),

            // ----------------------------------------------------
            // PREFERENCES
            // ----------------------------------------------------

            const PopupMenuItem<String>(
              value: 'Preferences',
              child: Row(
                children: [
                  Icon(Icons.settings_outlined, size: 20),
                  SizedBox(width: 10),
                  Text('Preferences'),
                ],
              ),
            ),

            const PopupMenuDivider(),

            // ----------------------------------------------------
            // SIGN OUT
            // ----------------------------------------------------

            PopupMenuItem<String>(
              enabled: true,
              child: TextButton.icon(
                icon: const Icon(
                  Icons.logout,
                  color: Colors.red,
                ),
                label: const Text(
                  'Sign Out',
                  style: TextStyle(
                    color: Colors.red,
                  ),
                ),
                onPressed: () async {

                  // Close popup menu.
                  Navigator.of(context).pop();

                  try {
                    // CUSTOMER AUTH CONTROLLER
                    final authController =
                        ref.read(customerAuthProvider);

                    // LOGOUT
                    await authController.logout();

                    if (!context.mounted) {
                      return;
                    }

                    // REFRESH CUSTOMER PROFILE
                    ref.invalidate(customerProfileProvider);

                    // NAVIGATE TO LOGIN
                    context.go('/login');

                  } catch (e) {
                    if (!context.mounted) {
                      return;
                    }

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Logout failed: $e',
                        ),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
            ),
          ],

          // ======================================================
          // USER MENU BUTTON
          // ======================================================

          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [

                // ------------------------------------------------
                // CUSTOMER CIRCLE AVATAR
                // ------------------------------------------------

                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.blue,
                  child: Text(
                    avatarLetter,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // ------------------------------------------------
                // CUSTOMER NAME
                // ------------------------------------------------

                ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 150,
                  ),
                  child: Text(
                    customerName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                const SizedBox(width: 2),

                // ------------------------------------------------
                // DROPDOWN ICON
                // ------------------------------------------------

                const Icon(
                  Icons.keyboard_arrow_down,
                  size: 18,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
