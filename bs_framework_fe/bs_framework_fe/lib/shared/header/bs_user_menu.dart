import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/bs_customer_auth_provider.dart';
import '../../core/footer/bs_footer_message_provider.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class BsUserMenu extends ConsumerWidget {
  const BsUserMenu({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final merchant = ref.watch(merchantProfileProvider);

    if (merchant != null) {
      return _buildMerchantMenu(context, ref, merchant);
    }

    final customerAsync = ref.watch(customerProfileProvider);

    return customerAsync.when(
      loading: () => const Padding(
        padding: EdgeInsets.symmetric(horizontal: 8),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (error, stackTrace) => const Text('Guest'),
      data: (customer) {
        if (customer == null) return const SizedBox.shrink();

        final name = customer['name']?.toString().trim();
        final customerName = name != null && name.isNotEmpty ? name : 'Customer';
        final email = customer['email']?.toString() ?? '';
        final phone = customer['phone']?.toString() ?? '';
        final initial = customerName[0].toUpperCase();

        return _buildMenuButton(
          context: context,
          name: customerName,
          email: email,
          phone: phone,
          initial: initial,
          onProfile: () => context.go('/customer/profile'),
          onSignOut: () async {
            try {
              await ref.read(customerAuthProvider).logout();

              if (!context.mounted) return;

              ref.invalidate(customerProfileProvider);
              context.go('/login');
            } catch (error) {
              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Sign out failed: $error')),
              );
            }
          },
        );
      },
    );
  }

  Widget _buildMerchantMenu(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> merchant,
  ) {
    final shopName = merchant['shop_name']?.toString().trim();
    final name = shopName != null && shopName.isNotEmpty
        ? shopName
        : 'Merchant';
    final email = merchant['email']?.toString() ?? '';
    final phone = merchant['phone']?.toString() ?? '';

    return _buildMenuButton(
      context: context,
      name: name,
      email: email,
      phone: phone,
      initial: name[0].toUpperCase(),
      onProfile: () => context.go('/merchant/profile'),
      onSignOut: () {
        ref.read(merchantProfileProvider.notifier).state = null;
        ref.read(merchantTokenProvider.notifier).state = null;
        context.go('/login');
      },
    );
  }

  Widget _buildMenuButton({
    required BuildContext context,
    required String name,
    required String email,
    required String phone,
    required String initial,
    required VoidCallback onProfile,
    required VoidCallback onSignOut,
  }) {
    return PopupMenuButton<String>(
      tooltip: 'User menu',
      offset: const Offset(0, 44),
      onSelected: (value) {
        if (value == 'Profile') {
          onProfile();
        } else if (value == 'Sign Out') {
          onSignOut();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<String>(
          enabled: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: Theme.of(context).textTheme.titleSmall),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(email, style: Theme.of(context).textTheme.bodySmall),
              ],
              if (phone.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(phone, style: Theme.of(context).textTheme.bodySmall),
              ],
            ],
          ),
        ),
        const PopupMenuDivider(),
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
        const PopupMenuItem<String>(
          value: 'Sign Out',
          child: Row(
            children: [
              Icon(Icons.logout, size: 20, color: Colors.red),
              SizedBox(width: 10),
              Text('Sign Out', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.blue,
              child: Text(
                initial,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 150),
              child: Text(
                name,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            const SizedBox(width: 2),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }
}