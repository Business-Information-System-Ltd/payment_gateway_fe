
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/bs_customer_auth_provider.dart';

class SettingsProfilePage extends ConsumerWidget {
  const SettingsProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final customerAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Profile'),
        centerTitle: false,
      ),

      body: customerAsync.when(
        // ========================================================
        // LOADING
        // ========================================================

        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        // ========================================================
        // ERROR
        // ========================================================

        error: (error, stackTrace) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    color: Colors.red,
                    size: 48,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Unable to load customer information.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      ref.invalidate(customerProfileProvider);
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },

        // ========================================================
        // CUSTOMER DATA
        // ========================================================

        data: (customer) {
          if (customer == null) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.person_off_outlined,
                    size: 56,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text(
                    'No customer is logged in.',
                    style: TextStyle(
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            );
          }

          // ------------------------------------------------------
          // CUSTOMER INFORMATION
          // ------------------------------------------------------

          final String name =
              customer['name']?.toString().trim().isNotEmpty == true
                  ? customer['name'].toString().trim()
                  : 'Customer';

          final String email =
              customer['email']?.toString() ?? '';

          final String phone =
              customer['phone']?.toString() ?? '';

          final String address =
              customer['address']?.toString() ?? '';

          final String username =
              customer['username']?.toString() ?? '';

          final String customerId =
              customer['id']?.toString() ?? '';

          final String initial =
              name.isNotEmpty ? name[0].toUpperCase() : '?';

          // ------------------------------------------------------
          // PROFILE PAGE UI
          // ------------------------------------------------------

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 850,
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    // ============================================
                    // PROFILE HEADER
                    // ============================================

                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(28),

                        child: Column(
                          children: [

                            CircleAvatar(
                              radius: 48,
                              backgroundColor: Colors.blue,
                              child: Text(
                                initial,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 38,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            Text(
                              name,
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),

                            const SizedBox(height: 6),

                            Text(
                              email,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(
                                    color: Colors.grey,
                                  ),
                            ),

                            const SizedBox(height: 12),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(
                                  alpha: 0.1,
                                ),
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
                                    'Logged In Customer',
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

                    // ============================================
                    // PERSONAL INFORMATION
                    // ============================================

                    Text(
                      'Personal Information',
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),

                    const SizedBox(height: 12),

                    Card(
                      elevation: 1,
                      child: Padding(
                        padding: const EdgeInsets.all(20),

                        child: Column(
                          children: [

                            _ProfileInfoTile(
                              icon: Icons.badge_outlined,
                              label: 'Customer ID',
                              value: customerId,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoTile(
                              icon: Icons.person_outline,
                              label: 'Full Name',
                              value: name,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoTile(
                              icon: Icons.alternate_email,
                              label: 'Username',
                              value: username,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoTile(
                              icon: Icons.email_outlined,
                              label: 'Email Address',
                              value: email,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoTile(
                              icon: Icons.phone_outlined,
                              label: 'Phone Number',
                              value: phone,
                            ),

                            const Divider(height: 28),

                            _ProfileInfoTile(
                              icon: Icons.location_on_outlined,
                              label: 'Address',
                              value: address,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // ============================================
                    // REFRESH PROFILE
                    // ============================================

                    OutlinedButton.icon(
                      onPressed: () {
                        ref.invalidate(customerProfileProvider);
                      },
                      icon: const Icon(Icons.refresh),
                      label: const Text('Refresh Profile'),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================
// PROFILE INFORMATION TILE
// ============================================================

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

        // ICON
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: Colors.blue.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: Colors.blue,
            size: 22,
          ),
        ),

        const SizedBox(width: 14),

        // LABEL AND VALUE
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                ),
              ),

              const SizedBox(height: 5),

              SelectableText(
                value.isEmpty ? 'Not provided' : value,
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
