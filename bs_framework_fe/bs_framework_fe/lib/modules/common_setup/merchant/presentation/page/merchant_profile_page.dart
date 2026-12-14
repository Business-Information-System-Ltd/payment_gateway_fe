import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantProfilePage extends ConsumerWidget {
  const MerchantProfilePage({super.key, required this.apiService});
  final MerchantApiService apiService;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final merchant = ref.watch(merchantProfileProvider);

    if (merchant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Merchant Profile')),
        body: const Center(
          child: Text('No merchant is signed in. Please sign in again.'),
        ),
      );
    }

    final shopName = _value(merchant, 'shop_name', fallback: 'Merchant');
    final initial = shopName.isNotEmpty ? shopName[0].toUpperCase() : '?';

    return Scaffold(
      appBar: AppBar(title: const Text('Merchant Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 850),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 48,
                          child: Text(
                            initial,
                            style: const TextStyle(
                              fontSize: 38,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          shopName,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _value(merchant, 'email'),
                          style: Theme.of(
                            context,
                          ).textTheme.bodyMedium?.copyWith(color: Colors.grey),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_user_outlined,
                                size: 16,
                                color: Colors.green,
                              ),
                              SizedBox(width: 6),
                              Text(
                                'Login as Merchant',
                                style: TextStyle(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Business Information',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        const Divider(height: 28),
                        _ProfileInfoTile(
                          icon: Icons.storefront_outlined,
                          label: 'Shop Name',
                          value: shopName,
                        ),
                        const Divider(height: 28),
                        _ProfileInfoTile(
                          icon: Icons.business_outlined,
                          label: 'Business Name',
                          value: _value(merchant, 'business_name'),
                        ),
                        const Divider(height: 28),
                        _ProfileInfoTile(
                          icon: Icons.person_outline,
                          label: 'Owner Name',
                          value: _value(merchant, 'owner_name'),
                        ),
                        const Divider(height: 28),
                        _ProfileInfoTile(
                          icon: Icons.email_outlined,
                          label: 'Email Address',
                          value: _value(merchant, 'email'),
                        ),
                        const Divider(height: 28),
                        _ProfileInfoTile(
                          icon: Icons.phone_outlined,
                          label: 'Phone Number',
                          value: _value(merchant, 'phone'),
                        ),
                        const Divider(height: 28),
                      ],
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    ref.invalidate(merchantProfileProvider);
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Profile'),
                ),

                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _value(
    Map<String, dynamic> data,
    String key, {
    String fallback = 'Not provided',
  }) {
    final value = data[key]?.toString().trim();
    return value == null || value.isEmpty ? fallback : value;
  }
}

class _ProfileInfoTile extends StatelessWidget {
  const _ProfileInfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(color: Colors.grey, fontSize: 13),
              ),
              const SizedBox(height: 5),
              SelectableText(
                value,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
