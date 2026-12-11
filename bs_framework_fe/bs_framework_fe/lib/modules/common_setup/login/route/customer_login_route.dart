import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/core/auth/bs_customer_auth_provider.dart';

import '../presentation/page/login_page.dart';
import '../presentation/page/signup_page.dart';
import 'package:bizsoft_frontend_framework/core/auth/bs_portal_auth_provider.dart';
// ============================================================================
// CUSTOMER LOGIN ROUTE
// ============================================================================

class CustomerLoginRoute extends ConsumerStatefulWidget {
  const CustomerLoginRoute({
    super.key,
  });

  @override
  ConsumerState<CustomerLoginRoute> createState() =>
      _CustomerLoginRouteState();
}

class _CustomerLoginRouteState
    extends ConsumerState<CustomerLoginRoute> {

  bool _loading = false;

  // Loading message
  String _loadingMessage = 'Please wait...';

  // ==========================================================================
  // LOGIN
  // ==========================================================================

  Future<void> _login(
    String email,
    String password,
  ) async {
    if (_loading) return;

    setState(() {
      _loading = true;
      _loadingMessage = 'Signing in...';
    });

    try {
      final response = await ref
          .read(customerAuthProvider)
          .login(
            email: email.trim(),
            password: password,
          );

      if (!mounted) return;

      final customer = response['customer'];
      final token = response['token']?.toString();

if (token == null || token.isEmpty) {
  throw Exception('Customer authentication token is missing.');
}

await ref.read(bsPortalAuthStorageProvider).saveLogin(
  token: token,
  role: 'customer',
);

      String customerName = 'Customer';

      if (customer is Map) {
        customerName =
            customer['name']?.toString() ?? 'Customer';
      }

      ref.invalidate(customerProfileProvider);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome $customerName'),
          backgroundColor: Colors.green,
        ),
      );

      context.go('/');

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_cleanErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMessage = 'Please wait...';
        });
      }
    }
  }

  // ==========================================================================
  // SIGN UP
  // ==========================================================================

  Future<void> _signup({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {

     if (_loading) return;

    setState(() {
      _loading = true;
      _loadingMessage = 'Creating your account...';
    });

    try {
     
      final response = await ref
          .read(customerAuthProvider)
          .signup(
            name: name.trim(),
            email: email.trim(),
            phone: phone.trim(),
            address: address.trim(),
            password: password,
          );

      if (!mounted) return;

     
      final customer = response['customer'];

      String customerName = name;

      if (customer is Map) {
        customerName =
            customer['name']?.toString() ?? name;
      }

      // ------------------------------------------------------------
      // 3. REFRESH CUSTOMER PROFILE
      // ------------------------------------------------------------

      ref.invalidate(customerProfileProvider);

      // ------------------------------------------------------------
      // 4. SHOW SUCCESS MESSAGE
      // ------------------------------------------------------------

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Account created successfully. Welcome $customerName',
          ),
          backgroundColor: Colors.green,
        ),
      );

    
      Navigator.of(context).pop();

    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_cleanErrorMessage(e)),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMessage = 'Please wait...';
        });
      }
    }
  }

  // OPEN SIGNUP PAGE
  

  void _openSignup() {
    // if (_loading) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) {
          return SignUpPage(
            onSignUp: _signup,
            onLogin: () {
              Navigator.of(context).pop();
            },
          );
        },
      ),
    );
  }

  // ==========================================================================
  // CLEAN ERROR MESSAGE
  // ==========================================================================

  String _cleanErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring('Exception: '.length);
    }

    return message;
  }

  // ==========================================================================
  // BUILD LOGIN PAGE
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [

        // ----------------------------------------------------------
        // LOGIN PAGE
        // ----------------------------------------------------------

        LoginPage(
          onLogin: _login,
          onCreateAccount: _openSignup,
        ),

        // ----------------------------------------------------------
        // LOADING OVERLAY
        // ----------------------------------------------------------

        if (_loading)
          Positioned.fill(
            child: AbsorbPointer(
              absorbing: true,
              child: Container(
                color: Colors.black45,
                child: Center(
                  child: Card(
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 35,
                        vertical: 30,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [

                          // CIRCULAR PROGRESS INDICATOR

                          const SizedBox(
                            width: 45,
                            height: 45,
                            child: CircularProgressIndicator(
                              strokeWidth: 4,
                              valueColor:
                                  AlwaysStoppedAnimation<Color>(
                                Colors.blue,
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),

                          // LOADING MESSAGE

                          Text(
                            _loadingMessage,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Please wait...',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

// ============================================================================
// CUSTOMER DASHBOARD PAGE
// ============================================================================

class CustomerLoginSuccessPage extends ConsumerWidget {
  const CustomerLoginSuccessPage({
    super.key,
  });

  @override
  Widget build(
    BuildContext context,
    WidgetRef ref,
  ) {
    final customerAsync = ref.watch(customerProfileProvider);

    return Scaffold(
      body: customerAsync.when(

        // LOADING

        loading: () {
          return const Center(
            child: CircularProgressIndicator(),
          );
        },

        // ERROR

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
                    size: 60,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Unable to load customer data',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    error.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      ref.invalidate(customerProfileProvider);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        },

        // DATA

        data: (customer) {
          if (customer == null) {
            return const Center(
              child: Text(
                'Customer data not found. Please sign in again.',
              ),
            );
          }

          final customerId =
              customer['id']?.toString() ?? '-';

          final name =
              customer['name']?.toString() ?? '-';

          final email =
              customer['email']?.toString() ?? '-';

          final phone =
              customer['phone']?.toString() ?? '-';

          final address =
              customer['address']?.toString() ?? '-';

          final username =
              customer['username']?.toString() ?? '-';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 700,
                ),
                /*child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [

                    const SizedBox(height: 20),

                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 70,
                    ),

                    const SizedBox(height: 16),

                    Text(
                      'Welcome, $name',
                      textAlign: TextAlign.center,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall,
                    ),

                    const SizedBox(height: 30),

                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [

                            Text(
                              'Customer Information',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleLarge,
                            ),

                            const SizedBox(height: 20),

                            _CustomerInfoRow(
                              icon: Icons.badge_outlined,
                              label: 'Customer ID',
                              value: customerId,
                            ),

                            const Divider(),

                            _CustomerInfoRow(
                              icon: Icons.person_outline,
                              label: 'Name',
                              value: name,
                            ),

                            const Divider(),

                            _CustomerInfoRow(
                              icon: Icons.email_outlined,
                              label: 'Email',
                              value: email,
                            ),

                            const Divider(),

                            _CustomerInfoRow(
                              icon: Icons.phone_outlined,
                              label: 'Phone',
                              value: phone,
                            ),

                            const Divider(),

                            _CustomerInfoRow(
                              icon: Icons.location_on_outlined,
                              label: 'Address',
                              value: address,
                            ),

                            const Divider(),

                            _CustomerInfoRow(
                              icon: Icons.account_circle_outlined,
                              label: 'Username',
                              value: username,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    Align(
                      alignment: Alignment.centerRight,
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          try {
                            await ref
                                .read(customerAuthProvider)
                                .logout();

                            if (!context.mounted) return;

                            ref.invalidate(
                              customerProfileProvider,
                            );

                            context.go('/login');

                          } catch (e) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Logout failed: ${e.toString()}',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Sign Out'),
                      ),
                    ),
                  ],
                ),*/
              ),
            ),
          );
        },
      ),
    );
  }
}

// ============================================================================
// CUSTOMER INFORMATION ROW
// ============================================================================

class _CustomerInfoRow extends StatelessWidget {
  const _CustomerInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 10,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 22,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }
}