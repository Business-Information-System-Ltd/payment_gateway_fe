import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantDashboardPage extends ConsumerWidget {
  const MerchantDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final merchant = ref.watch(merchantProfileProvider);

    if (merchant == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Merchant Dashboard')),
        body: const Center(
          child: Text('Merchant information is not available. Please sign in again.'),
        ),
      );
    }

    final shopName = _value(merchant, 'shop_name', fallback: 'Merchant');

    return Scaffold(
      appBar: AppBar(title: const Text('Merchant Dashboard')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome, $shopName',
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text('You are signed in to your merchant account.'),
                      const SizedBox(height: 20),
                      FilledButton.icon(
                        onPressed: () => context.go('/merchant/profile'),
                        icon: const Icon(Icons.person_outline),
                        label: const Text('View merchant profile'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.storefront_outlined),
                  title: const Text('Business account'),
                  subtitle: Text(_value(merchant, 'business_name')),
                ),
              ),
            ],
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