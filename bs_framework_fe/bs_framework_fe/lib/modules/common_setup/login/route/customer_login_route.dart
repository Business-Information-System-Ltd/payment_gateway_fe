// import 'package:bizsoft_frontend_framework/sample/sample_home_page.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import '../../../../../core/auth/bs_customer_auth_provider.dart';
// import 'package:go_router/go_router.dart';
// import '../presentation/page/login_page.dart';
// import '../presentation/page/signup_page.dart';
// import 'package:go_router/go_router.dart';

// class CustomerLoginRoute extends ConsumerStatefulWidget {
//   const CustomerLoginRoute({
//     super.key,
//   });

//   @override
//   ConsumerState<CustomerLoginRoute> createState() =>
//       _CustomerLoginRouteState();
// }

// class _CustomerLoginRouteState extends ConsumerState<CustomerLoginRoute> {
//   bool _loading = false;

//   // ============================================================
//   // LOGIN
//   // ============================================================

//   Future<void> _login(
//     String email,
//     String password,
//   ) async {
//     if (_loading) {
//       return;
//     }

//     setState(() {
//       _loading = true;
//     });

//     try {
//       final controller = ref.read(customerAuthProvider);

//       final response = await controller.login(
//         email: email,
//         password: password,
//       );

//       if (!mounted) {
//         return;
//       }

//       final customer =
//           response['customer'] as Map<String, dynamic>?;

//       final customerName =
//           customer?['name']?.toString() ?? 'Customer';

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Welcome $customerName',
//           ),
//           backgroundColor: Colors.green,
//         ),
//       );

//       // ----------------------------------------------------------
//       // LOGIN SUCCESS
//       // ----------------------------------------------------------

      
        
//         context.go('/customer/dashboard');
        
      
//     } catch (e) {
//       if (!mounted) {
//         return;
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             _cleanErrorMessage(e),
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _loading = false;
//         });
//       }
//     }
//   }

//   // ============================================================
//   // SIGN UP
//   // ============================================================

//   Future<void> _signup({
//     required String name,
//     required String email,
//     required String phone,
//     required String address,
//     required String password,
//   }) async {
//     if (_loading) {
//       return;
//     }

//     setState(() {
//       _loading = true;
//     });

//     try {
//       final controller = ref.read(customerAuthProvider);

//       final response = await controller.signup(
//         name: name,
//         email: email,
//         phone: phone,
//         address: address,
//         password: password,
//       );

//       if (!mounted) {
//         return;
//       }

//       final customer =
//           response['customer'] as Map<String, dynamic>?;

//       final customerName =
//           customer?['name']?.toString() ?? name;

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Account created for $customerName',
//           ),
//           backgroundColor: Colors.green,
//         ),
//       );

//       // ----------------------------------------------------------
//       // SIGN UP SUCCESS
//       // ----------------------------------------------------------

//       Navigator.of(context).pushReplacement(
//         MaterialPageRoute<void>(
//           builder: (_) => const LoginPage(),
//         ),
//       );
//     } catch (e) {
//       if (!mounted) {
//         return;
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             _cleanErrorMessage(e),
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//     } finally {
//       if (mounted) {
//         setState(() {
//           _loading = false;
//         });
//       }
//     }
//   }

//   // ============================================================
//   // OPEN SIGN UP PAGE
//   // ============================================================

//   void _openSignup() {
//     if (_loading) {
//       return;
//     }

//     Navigator.of(context).push(
//       MaterialPageRoute<void>(
//         builder: (_) => SignUpPage(
//           onSignUp: _signup,
//           onLogin: () {
//             Navigator.of(context).pop();
//           },
//         ),
//       ),
//     );
//   }

//   // ============================================================
//   // ERROR MESSAGE
//   // ============================================================

//   String _cleanErrorMessage(Object error) {
//     final message = error.toString();

//     if (message.startsWith('Exception: ')) {
//       return message.substring('Exception: '.length);
//     }

//     return message;
//   }

//   // ============================================================
//   // BUILD
//   // ============================================================

//   @override
//   Widget build(BuildContext context) {
//     return Stack(
//       children: [
//         // --------------------------------------------------------
//         // LOGIN PAGE
//         // --------------------------------------------------------

//         LoginPage(
//           onLogin: _login,
//           onCreateAccount: _openSignup,
//         ),

//         // --------------------------------------------------------
//         // LOADING OVERLAY
//         // --------------------------------------------------------

//         if (_loading)
//           Positioned.fill(
//             child: Container(
//               color: Colors.black26,
//               child: const Center(
//                 child: Card(
//                   elevation: 6,
//                   child: Padding(
//                     padding: EdgeInsets.all(24),
//                     child: Column(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         SizedBox(
//                           width: 35,
//                           height: 35,
//                           child: CircularProgressIndicator(),
//                         ),
//                         SizedBox(height: 16),
//                         Text(
//                           'Please wait...',
//                           style: TextStyle(
//                             fontSize: 16,
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//       ],
//     );
//   }
// }

// // // ============================================================================
// // // CUSTOMER SUCCESS / DASHBOARD PAGE
// // // ============================================================================

// // class CustomerLoginSuccessPage extends ConsumerWidget {
// //   const CustomerLoginSuccessPage({
// //     super.key,
// //   });

// //   @override
// //   Widget build(
// //     BuildContext context,
// //     WidgetRef ref,
// //   ) {
// //     final controller = ref.read(customerAuthProvider);

// //     return Scaffold(
// //       appBar: AppBar(
// //         title: const Text(
// //           'Customer Dashboard',
// //         ),
// //         actions: [
// //           IconButton(
// //             tooltip: 'Sign out',
// //             icon: const Icon(Icons.logout),
// //             onPressed: () => _logout(
// //               context,
// //               ref,
// //             ),
// //           ),
// //         ],
// //       ),

// //       // ----------------------------------------------------------------------
// //       // BODY
// //       // ----------------------------------------------------------------------

// //       body: FutureBuilder<Map<String, dynamic>?>(
// //         future: controller.getCustomer(),
// //         builder: (
// //           context,
// //           snapshot,
// //         ) {
// //           // ------------------------------------------------------------
// //           // LOADING
// //           // ------------------------------------------------------------

// //           if (snapshot.connectionState ==
// //               ConnectionState.waiting) {
// //             return const Center(
// //               child: CircularProgressIndicator(),
// //             );
// //           }

// //           // ------------------------------------------------------------
// //           // ERROR
// //           // ------------------------------------------------------------

// //           if (snapshot.hasError) {
// //             return Center(
// //               child: Padding(
// //                 padding: const EdgeInsets.all(24),
// //                 child: Column(
// //                   mainAxisSize: MainAxisSize.min,
// //                   children: [
// //                     const Icon(
// //                       Icons.error_outline,
// //                       size: 60,
// //                       color: Colors.red,
// //                     ),

// //                     const SizedBox(height: 16),

// //                     const Text(
// //                       'Unable to load customer data',
// //                       style: TextStyle(
// //                         fontSize: 18,
// //                         fontWeight: FontWeight.bold,
// //                       ),
// //                     ),

// //                     const SizedBox(height: 10),

// //                     Text(
// //                       snapshot.error.toString(),
// //                       textAlign: TextAlign.center,
// //                     ),
// //                   ],
// //                 ),
// //               ),
// //             );
// //           }

// //           // ------------------------------------------------------------
// //           // NO CUSTOMER DATA
// //           // ------------------------------------------------------------

// //           final customer = snapshot.data;

// //           if (customer == null) {
// //             return const Center(
// //               child: Text(
// //                 'Customer data not found.',
// //               ),
// //             );
// //           }

// //           // ------------------------------------------------------------
// //           // CUSTOMER DATA
// //           // ------------------------------------------------------------

// //           final customerId =
// //               customer['id']?.toString() ?? '-';

// //           final name =
// //               customer['name']?.toString() ?? '-';

// //           final email =
// //               customer['email']?.toString() ?? '-';

// //           final phone =
// //               customer['phone']?.toString() ?? '-';

// //           final address =
// //               customer['address']?.toString() ?? '-';

// //           final username =
// //               customer['username']?.toString() ?? '-';

// //           return SingleChildScrollView(
// //             padding: const EdgeInsets.all(24),
// //             child: Center(
// //               child: ConstrainedBox(
// //                 constraints: const BoxConstraints(
// //                   maxWidth: 700,
// //                 ),
// //                 child: Column(
// //                   crossAxisAlignment:
// //                       CrossAxisAlignment.stretch,
// //                   children: [
// //                     // ------------------------------------------------
// //                     // SUCCESS ICON
// //                     // ------------------------------------------------

// //                     const SizedBox(height: 20),

// //                     const Center(
// //                       child: Icon(
// //                         Icons.check_circle,
// //                         color: Colors.green,
// //                         size: 80,
// //                       ),
// //                     ),

// //                     const SizedBox(height: 20),

// //                     const Center(
// //                       child: Text(
// //                         'Login Successful',
// //                         style: TextStyle(
// //                           fontSize: 26,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                     ),

// //                     const SizedBox(height: 8),

// //                     Center(
// //                       child: Text(
// //                         'Welcome, $name',
// //                         style: const TextStyle(
// //                           fontSize: 18,
// //                           color: Colors.grey,
// //                         ),
// //                       ),
// //                     ),

// //                     const SizedBox(height: 30),

// //                     // ------------------------------------------------
// //                     // CUSTOMER INFORMATION CARD
// //                     // ------------------------------------------------

// //                     Card(
// //                       elevation: 3,
// //                       child: Padding(
// //                         padding: const EdgeInsets.all(20),
// //                         child: Column(
// //                           crossAxisAlignment:
// //                               CrossAxisAlignment.start,
// //                           children: [
// //                             const Text(
// //                               'Customer Information',
// //                               style: TextStyle(
// //                                 fontSize: 20,
// //                                 fontWeight: FontWeight.bold,
// //                               ),
// //                             ),

// //                             const SizedBox(height: 20),

// //                             _CustomerInfoRow(
// //                               icon: Icons.badge_outlined,
// //                               label: 'Customer ID',
// //                               value: customerId,
// //                             ),

// //                             const Divider(),

// //                             _CustomerInfoRow(
// //                               icon: Icons.person_outline,
// //                               label: 'Name',
// //                               value: name,
// //                             ),

// //                             const Divider(),

// //                             _CustomerInfoRow(
// //                               icon: Icons.email_outlined,
// //                               label: 'Email',
// //                               value: email,
// //                             ),

// //                             const Divider(),

// //                             _CustomerInfoRow(
// //                               icon: Icons.phone_outlined,
// //                               label: 'Phone',
// //                               value: phone,
// //                             ),

// //                             const Divider(),

// //                             _CustomerInfoRow(
// //                               icon: Icons.location_on_outlined,
// //                               label: 'Address',
// //                               value: address,
// //                             ),

// //                             const Divider(),

// //                             _CustomerInfoRow(
// //                               icon: Icons.account_circle_outlined,
// //                               label: 'Username',
// //                               value: username,
// //                             ),
// //                           ],
// //                         ),
// //                       ),
// //                     ),

// //                     const SizedBox(height: 30),

// //                     // ------------------------------------------------
// //                     // LOGOUT BUTTON
// //                     // ------------------------------------------------

// //                     SizedBox(
// //                       height: 50,
// //                       child: ElevatedButton.icon(
// //                         onPressed: () => _logout(
// //                           context,
// //                           ref,
// //                         ),
// //                         icon: const Icon(
// //                           Icons.logout,
// //                         ),
// //                         label: const Text(
// //                           'Sign out',
// //                         ),
// //                       ),
// //                     ),

// //                     const SizedBox(height: 20),
// //                   ],
// //                 ),
// //               ),
// //             ),
// //           );
// //         },
// //       ),
// //     );
// //   }

// class CustomerLoginSuccessPage extends ConsumerWidget {
//   const CustomerLoginSuccessPage({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final controller = ref.read(customerAuthProvider);

//     return FutureBuilder<Map<String, dynamic>?>(
//       future: controller.getCustomer(),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return const Center(
//             child: CircularProgressIndicator(),
//           );
//         }

//         if (snapshot.hasError) {
//           return Center(
//             child: Text(
//               'Unable to load customer data: ${snapshot.error}',
//             ),
//           );
//         }

//         final customer = snapshot.data;

//         if (customer == null) {
//           return const Center(
//             child: Text('Customer data not found.'),
//           );
//         }

//         final customerId = customer['id']?.toString() ?? '-';
//         final name = customer['name']?.toString() ?? '-';
//         final email = customer['email']?.toString() ?? '-';
//         final phone = customer['phone']?.toString() ?? '-';
//         final address = customer['address']?.toString() ?? '-';
//         final username = customer['username']?.toString() ?? '-';

//         return SingleChildScrollView(
//           padding: const EdgeInsets.all(24),
//           child: Center(
//             child: ConstrainedBox(
//               constraints: const BoxConstraints(maxWidth: 700),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   const SizedBox(height: 20),

//                   const Icon(
//                     Icons.check_circle,
//                     color: Colors.green,
//                     size: 70,
//                   ),

//                   const SizedBox(height: 16),

//                   Text(
//                     'Welcome, $name',
//                     textAlign: TextAlign.center,
//                     style: Theme.of(context).textTheme.headlineSmall,
//                   ),

//                   const SizedBox(height: 30),

//                   Card(
//                     child: Padding(
//                       padding: const EdgeInsets.all(20),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Customer Information',
//                             style: Theme.of(context).textTheme.titleLarge,
//                           ),

//                           const SizedBox(height: 20),

//                           _CustomerInfoRow(
//                             icon: Icons.badge_outlined,
//                             label: 'Customer ID',
//                             value: customerId,
//                           ),
//                           const Divider(),

//                           _CustomerInfoRow(
//                             icon: Icons.person_outline,
//                             label: 'Name',
//                             value: name,
//                           ),
//                           const Divider(),

//                           _CustomerInfoRow(
//                             icon: Icons.email_outlined,
//                             label: 'Email',
//                             value: email,
//                           ),
//                           const Divider(),

//                           _CustomerInfoRow(
//                             icon: Icons.phone_outlined,
//                             label: 'Phone',
//                             value: phone,
//                           ),
//                           const Divider(),

//                           _CustomerInfoRow(
//                             icon: Icons.location_on_outlined,
//                             label: 'Address',
//                             value: address,
//                           ),
//                           const Divider(),

//                           _CustomerInfoRow(
//                             icon: Icons.account_circle_outlined,
//                             label: 'Username',
//                             value: username,
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),

//                   const SizedBox(height: 20),

//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: OutlinedButton.icon(
//                       onPressed: () async {
//                         try {
//                           await ref
//                               .read(customerAuthProvider)
//                               .logout();

//                           if (!context.mounted) return;

//                           context.go('/login');
//                         } catch (e) {
//                           if (!context.mounted) return;

//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text('Logout failed: $e'),
//                             ),
//                           );
//                         }
//                       },
//                       icon: const Icon(Icons.logout),
//                       label: const Text('Sign Out'),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }
//   // ============================================================
//   // LOGOUT
//   // ============================================================

//   Future<void> _logout(
//     BuildContext context,
//     WidgetRef ref,
//   ) async {
//     try {
//       await ref
//           .read(customerAuthProvider)
//           .logout();

//       if (!context.mounted) {
//         return;
//       }

//       Navigator.of(context).pushAndRemoveUntil(
//         MaterialPageRoute<void>(
//           builder: (_) => const CustomerLoginRoute(),
//         ),
//         (route) => false,
//       );
//     } catch (e) {
//       if (!context.mounted) {
//         return;
//       }

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text(
//             'Logout failed: ${e.toString()}',
//           ),
//           backgroundColor: Colors.red,
//         ),
//       );
//     }
//   }


// // ============================================================================
// // CUSTOMER INFO ROW
// // ============================================================================

// class _CustomerInfoRow extends StatelessWidget {
//   const _CustomerInfoRow({
//     required this.icon,
//     required this.label,
//     required this.value,
//   });

//   final IconData icon;
//   final String label;
//   final String value;

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(
//         vertical: 10,
//       ),
//       child: Row(
//         crossAxisAlignment:
//             CrossAxisAlignment.start,
//         children: [
//           Icon(
//             icon,
//             size: 22,
//             color: Colors.blue,
//           ),

//           const SizedBox(width: 12),

//           SizedBox(
//             width: 120,
//             child: Text(
//               label,
//               style: const TextStyle(
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),

//           const SizedBox(width: 12),

//           Expanded(
//             child: Text(
//               value,
//               style: const TextStyle(
//                 color: Colors.black87,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }


// }

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:bizsoft_frontend_framework/core/auth/bs_customer_auth_provider.dart';

import '../presentation/page/login_page.dart';
import '../presentation/page/signup_page.dart';

// ============================================================================
// CUSTOMER LOGIN ROUTE
// ============================================================================

class CustomerLoginRoute extends ConsumerStatefulWidget {
  const CustomerLoginRoute({super.key});

  @override
  ConsumerState<CustomerLoginRoute> createState() =>
      _CustomerLoginRouteState();
}

class _CustomerLoginRouteState extends ConsumerState<CustomerLoginRoute> {
  bool _loading = false;

  // ==========================================================================
  // LOGIN
  // ==========================================================================

  Future<void> _login(String email, String password) async {
    if (_loading) return;

    setState(() {
      _loading = true;
    });

    try {
      final controller = ref.read(customerAuthProvider);

      final response = await controller.login(
        email: email,
        password: password,
      );

      if (!mounted) return;

      final customer = response['customer'] as Map<String, dynamic>?;

      final customerName =
          customer?['name']?.toString() ?? 'Customer';

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome $customerName'),
          backgroundColor: Colors.green,
        ),
      );

      // Login success: navigate through GoRouter.
      context.go('/customer/dashboard');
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
    });

    try {
      final controller = ref.read(customerAuthProvider);

      final response = await controller.signup(
        name: name,
        email: email,
        phone: phone,
        address: address,
        password: password,
      );

      if (!mounted) return;

      final customer = response['customer'] as Map<String, dynamic>?;

      final customerName =
          customer?['name']?.toString() ?? name;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Account created for $customerName. Please sign in.'),
          backgroundColor: Colors.green,
        ),
      );

      // Close the signup page and return to the existing login page.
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
        });
      }
    }
  }

  // ==========================================================================
  // OPEN SIGN UP PAGE
  // ==========================================================================

  void _openSignup() {
    if (_loading) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SignUpPage(
          onSignUp: _signup,
          onLogin: () {
            Navigator.of(context).pop();
          },
        ),
      ),
    );
  }

  // ==========================================================================
  // ERROR MESSAGE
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
        LoginPage(
          onLogin: _login,
          onCreateAccount: _openSignup,
        ),

        if (_loading)
          Positioned.fill(
            child: Container(
              color: Colors.black26,
              child: const Center(
                child: Card(
                  elevation: 6,
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 35,
                          height: 35,
                          child: CircularProgressIndicator(),
                        ),
                        SizedBox(height: 16),
                        Text(
                          'Please wait...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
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

class CustomerLoginSuccessPage extends ConsumerStatefulWidget {
  const CustomerLoginSuccessPage({super.key});

  @override
  ConsumerState<CustomerLoginSuccessPage> createState() =>
      _CustomerLoginSuccessPageState();
}

class _CustomerLoginSuccessPageState
    extends ConsumerState<CustomerLoginSuccessPage> {
  late Future<Map<String, dynamic>?> _customerFuture;

  bool _loggingOut = false;

  @override
  void initState() {
    super.initState();

    _customerFuture = ref.read(customerAuthProvider).getCustomer();
  }

  // ==========================================================================
  // LOGOUT
  // ==========================================================================

  Future<void> _logout() async {
    if (_loggingOut) return;

    setState(() {
      _loggingOut = true;
    });

    try {
      await ref.read(customerAuthProvider).logout();

      if (!mounted) return;

      // Return to the GoRouter login route.
      context.go('/login');
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        _loggingOut = false;
      });
    }
  }

  // ==========================================================================
  // BUILD DASHBOARD
  // ==========================================================================

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>?>(
      future: _customerFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 60,
                    color: Colors.red,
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
                    snapshot.error.toString(),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _customerFuture =
                            ref.read(customerAuthProvider).getCustomer();
                      });
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        final customer = snapshot.data;

        if (customer == null) {
          return const Center(
            child: Text('Customer data not found. Please sign in again.'),
          );
        }

        final customerId = customer['id']?.toString() ?? '-';
        final name = customer['name']?.toString() ?? '-';
        final email = customer['email']?.toString() ?? '-';
        final phone = customer['phone']?.toString() ?? '-';
        final address = customer['address']?.toString() ?? '-';
        final username = customer['username']?.toString() ?? '-';

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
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
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),

                  const SizedBox(height: 30),

                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Customer Information',
                            style: Theme.of(context).textTheme.titleLarge,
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
                      onPressed: _loggingOut ? null : _logout,
                      icon: _loggingOut
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.logout),
                      label: Text(
                        _loggingOut ? 'Signing out...' : 'Sign Out',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
      padding: const EdgeInsets.symmetric(vertical: 10),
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
