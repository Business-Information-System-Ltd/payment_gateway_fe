// import 'package:flutter/material.dart';

// class SignUpPage extends StatefulWidget {
//   const SignUpPage({
//     super.key,
//     this.onSignUp,
//     this.onGoogleSignUp,
//     this.onLogin,
//   });

//   final void Function({
//     required String name,
//     required String email,
//     required String phone,
//     required String address,
//     required String password,
//   })? onSignUp;

//   final VoidCallback? onGoogleSignUp;
//   final VoidCallback? onLogin;

//   @override
//   State<SignUpPage> createState() => _SignUpPageState();
// }

// class _SignUpPageState extends State<SignUpPage> {
//   final _formKey = GlobalKey<FormState>();

//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _phoneController = TextEditingController();
//   final _addressController = TextEditingController();
//   final _passwordController = TextEditingController();
//   final _confirmPasswordController = TextEditingController();

//   bool _passwordVisible = false;
//   bool _confirmPasswordVisible = false;

//   static const Color _navy = Color(0xFF142B52);
//   static const Color _blue = Color(0xFF3169D4);
//   static const Color _muted = Color(0xFF76839A);

//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _phoneController.dispose();
//     _addressController.dispose();
//     _passwordController.dispose();
//     _confirmPasswordController.dispose();
//     super.dispose();
//   }

//   String? _requiredValidator(String? value, String fieldName) {
//     if (value == null || value.trim().isEmpty) {
//       return '$fieldName is required';
//     }
//     return null;
//   }

//   void _submit() {
//     if (!_formKey.currentState!.validate()) return;

//     widget.onSignUp?.call(
//       name: _nameController.text.trim(),
//       email: _emailController.text.trim(),
//       phone: _phoneController.text.trim(),
//       address: _addressController.text.trim(),
//       password: _passwordController.text,
//     );
//   }

//   void _openLoginPage() {
//     if (widget.onLogin != null) {
//       widget.onLogin!.call();
//       return;
//     }

//     // Signup was opened from LoginPage using Navigator.push.
//     Navigator.of(context).pop();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: DecoratedBox(
//         decoration: const BoxDecoration(
//           gradient: LinearGradient(
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//             colors: [
//               Color(0xFF142B52),
//               Color(0xFF2857A4),
//               Color(0xFF5488DB),
//             ],
//           ),
//         ),
//         child: SafeArea(
//           child: Stack(
//             children: [
//               const Positioned(
//                 top: -90,
//                 right: -60,
//                 child: _DecorativeCircle(size: 250),
//               ),
//               const Positioned(
//                 bottom: -110,
//                 left: -80,
//                 child: _DecorativeCircle(size: 290),
//               ),
//               Center(
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.all(22),
//                   child: ConstrainedBox(
//                     constraints: const BoxConstraints(maxWidth: 470),
//                     child: _buildSignUpCard(),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildSignUpCard() {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(30, 28, 30, 24),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(24),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF081A36).withOpacity(0.25),
//             blurRadius: 40,
//             offset: const Offset(0, 20),
//           ),
//         ],
//       ),
//       child: Form(
//         key: _formKey,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             const SizedBox(height: 15),
//             const Text(
//               'Create account',
//               textAlign: TextAlign.center,
//               style: TextStyle(
//                 color: _navy,
//                 fontSize: 27,
//                 fontWeight: FontWeight.w800,
//                 letterSpacing: -0.5,
//               ),
//             ),
//             const SizedBox(height: 7),
//             const Text(
//               'Enter your details to get started',
//               textAlign: TextAlign.center,
//               style: TextStyle(color: _muted, fontSize: 14),
//             ),
//             const SizedBox(height: 26),

//             _buildLabel('Full name'),
//             _buildTextField(
//               controller: _nameController,
//               hint: 'Your name',
//               prefixIcon: Icons.person_outline_rounded,
//               keyboardType: TextInputType.name,
//               textInputAction: TextInputAction.next,
//               validator: (value) => _requiredValidator(value, 'Name'),
//             ),

//             _buildLabel('Email address'),
//             _buildTextField(
//               controller: _emailController,
//               hint: 'you@example.com',
//               prefixIcon: Icons.mail_outline_rounded,
//               keyboardType: TextInputType.emailAddress,
//               textInputAction: TextInputAction.next,
//               validator: (value) {
//                 final error = _requiredValidator(value, 'Email');
//                 if (error != null) return error;

//                 if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
//                     .hasMatch(value!.trim())) {
//                   return 'Enter a valid email address';
//                 }
//                 return null;
//               },
//             ),

//             _buildLabel('Phone number'),
//             _buildTextField(
//               controller: _phoneController,
//               hint: 'Your phone number',
//               prefixIcon: Icons.phone_outlined,
//               keyboardType: TextInputType.phone,
//               textInputAction: TextInputAction.next,
//               validator: (value) => _requiredValidator(value, 'Phone number'),
//             ),

//             _buildLabel('Address'),
//             _buildTextField(
//               controller: _addressController,
//               hint: 'Your address',
//               prefixIcon: Icons.location_on_outlined,
//               keyboardType: TextInputType.streetAddress,
//               textInputAction: TextInputAction.next,
//               validator: (value) => _requiredValidator(value, 'Address'),
//             ),

//             _buildLabel('Password'),
//             _buildTextField(
//               controller: _passwordController,
//               hint: 'At least 8 characters',
//               prefixIcon: Icons.lock_outline_rounded,
//               obscureText: !_passwordVisible,
//               textInputAction: TextInputAction.next,
//               suffixIcon: IconButton(
//                 tooltip: _passwordVisible ? 'Hide password' : 'Show password',
//                 onPressed: () {
//                   setState(() {
//                     _passwordVisible = !_passwordVisible;
//                   });
//                 },
//                 icon: Icon(
//                   _passwordVisible
//                       ? Icons.visibility_off_rounded
//                       : Icons.visibility_rounded,
//                   color: _muted,
//                   size: 20,
//                 ),
//               ),
//               validator: (value) {
//                 final error = _requiredValidator(value, 'Password');
//                 if (error != null) return error;

//                 if (value!.length < 12) {
//                   return 'Password must be at least 8 characters';
//                 }
//                 return null;
//               },
//             ),

//             _buildLabel('Confirm password'),
//             _buildTextField(
//               controller: _confirmPasswordController,
//               hint: 'Enter your password again',
//               prefixIcon: Icons.lock_outline_rounded,
//               obscureText: !_confirmPasswordVisible,
//               textInputAction: TextInputAction.done,
//               onFieldSubmitted: (_) => _submit(),
//               suffixIcon: IconButton(
//                 tooltip: _confirmPasswordVisible
//                     ? 'Hide password'
//                     : 'Show password',
//                 onPressed: () {
//                   setState(() {
//                     _confirmPasswordVisible = !_confirmPasswordVisible;
//                   });
//                 },
//                 icon: Icon(
//                   _confirmPasswordVisible
//                       ? Icons.visibility_off_rounded
//                       : Icons.visibility_rounded,
//                   color: _muted,
//                   size: 20,
//                 ),
//               ),
//               validator: (value) {
//                 final error = _requiredValidator(value, 'Confirm password');
//                 if (error != null) return error;

//                 if (value != _passwordController.text) {
//                   return 'Passwords do not match';
//                 }
//                 return null;
//               },
//             ),

//             const SizedBox(height: 22),
//             SizedBox(
//               height: 54,
//               child: ElevatedButton(
//                 onPressed: _submit,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: _blue,
//                   foregroundColor: Colors.white,
//                   elevation: 0,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                 ),
//                 child: const Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       'Create account',
//                       style: TextStyle(
//                         fontSize: 15,
//                         fontWeight: FontWeight.w700,
//                       ),
//                     ),
//                     SizedBox(width: 9),
//                     Icon(Icons.arrow_forward_rounded, size: 19),
//                   ],
//                 ),
//               ),
//             ),

//             const SizedBox(height: 22),
//             const Row(
//               children: [
//                 Expanded(child: Divider(color: Color(0xFFE7EBF1))),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: 14),
//                   child: Text(
//                     'OR SIGN UP WITH',
//                     style: TextStyle(
//                       color: _muted,
//                       fontSize: 10,
//                       fontWeight: FontWeight.w700,
//                       letterSpacing: 1,
//                     ),
//                   ),
//                 ),
//                 Expanded(child: Divider(color: Color(0xFFE7EBF1))),
//               ],
//             ),
//             const SizedBox(height: 16),

//             SizedBox(
//               height: 50,
//               child: OutlinedButton(
//                 onPressed: widget.onGoogleSignUp,
//                 style: OutlinedButton.styleFrom(
//                   foregroundColor: _navy,
//                   side: const BorderSide(color: Color(0xFFE1E6EF)),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(14),
//                   ),
//                 ),
//                 child: const Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     _GoogleMark(),
//                     SizedBox(width: 10),
//                     Text(
//                       'Continue with Google',
//                       style: TextStyle(
//                         fontSize: 14,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//             const SizedBox(height: 22),
//             Wrap(
//               alignment: WrapAlignment.center,
//               crossAxisAlignment: WrapCrossAlignment.center,
//               children: [
//                 const Text(
//                   'Already have an account? ',
//                   style: TextStyle(color: _muted, fontSize: 13),
//                 ),
//                 TextButton(
//                   onPressed: _openLoginPage,
//                   style: TextButton.styleFrom(
//                     foregroundColor: _blue,
//                     padding: EdgeInsets.zero,
//                     minimumSize: Size.zero,
//                     tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//                   ),
//                   child: const Text(
//                     'Sign in',
//                     style: TextStyle(fontWeight: FontWeight.w700),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildBrandMark() {
//     return Center(
//       child: Container(
//         width: 54,
//         height: 54,
//         decoration: BoxDecoration(
//           gradient: const LinearGradient(
//             colors: [Color(0xFF4D84E5), Color(0xFF2857A4)],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(17),
//           boxShadow: [
//             BoxShadow(
//               color: _blue.withOpacity(0.25),
//               blurRadius: 16,
//               offset: const Offset(0, 7),
//             ),
//           ],
//         ),
//         child: const Icon(
//           Icons.person_add_alt_1_rounded,
//           color: Colors.white,
//           size: 27,
//         ),
//       ),
//     );
//   }

//   Widget _buildLabel(String label) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 14, bottom: 7),
//       child: Text(
//         label,
//         style: const TextStyle(
//           color: _navy,
//           fontSize: 13,
//           fontWeight: FontWeight.w700,
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String hint,
//     required IconData prefixIcon,
//     TextInputType? keyboardType,
//     TextInputAction? textInputAction,
//     bool obscureText = false,
//     Widget? suffixIcon,
//     String? Function(String?)? validator,
//     void Function(String)? onFieldSubmitted,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       textInputAction: textInputAction,
//       obscureText: obscureText,
//       validator: validator,
//       onFieldSubmitted: onFieldSubmitted,
//       decoration: InputDecoration(
//         hintText: hint,
//         hintStyle: const TextStyle(
//           color: Color(0xFFAAB3C1),
//           fontSize: 13,
//         ),
//         prefixIcon: Icon(prefixIcon, color: _muted, size: 20),
//         suffixIcon: suffixIcon,
//         filled: true,
//         fillColor: const Color(0xFFF8FAFD),
//         contentPadding: const EdgeInsets.symmetric(
//           horizontal: 15,
//           vertical: 16,
//         ),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(13),
//           borderSide: const BorderSide(color: Color(0xFFE4E9F0)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(13),
//           borderSide: const BorderSide(color: Color(0xFFE4E9F0)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(13),
//           borderSide: const BorderSide(color: _blue, width: 1.5),
//         ),
//         errorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(13),
//           borderSide: const BorderSide(color: Color(0xFFD94B55)),
//         ),
//         focusedErrorBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(13),
//           borderSide: const BorderSide(
//             color: Color(0xFFD94B55),
//             width: 1.5,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _GoogleMark extends StatelessWidget {
//   const _GoogleMark();

//   @override
//   Widget build(BuildContext context) {
//     return const SizedBox(
//       width: 21,
//       height: 21,
//       child: Center(
//         child: Text(
//           'G',
//           style: TextStyle(
//             color: Color(0xFF4285F4),
//             fontSize: 21,
//             fontWeight: FontWeight.w800,
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _DecorativeCircle extends StatelessWidget {
//   const _DecorativeCircle({required this.size});

//   final double size;

//   @override
//   Widget build(BuildContext context) {
//     return IgnorePointer(
//       child: Container(
//         width: size,
//         height: size,
//         decoration: BoxDecoration(
//           shape: BoxShape.circle,
//           color: Colors.white.withOpacity(0.06),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({
    super.key,
    this.onSignUp,
    this.onGoogleSignUp,
    this.onLogin,
  });

  // Async callback: Wait until the signup API request completes.
  final Future<void> Function({
    required String name,
    required String email,
    required String phone,
    required String address,
    required String password,
  })? onSignUp;

  final VoidCallback? onGoogleSignUp;
  final VoidCallback? onLogin;

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  // Signup loading state
  bool _isSubmitting = false;

  static const Color _navy = Color(0xFF142B52);
  static const Color _blue = Color(0xFF3169D4);
  static const Color _muted = Color(0xFF76839A);

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ============================================================
  // VALIDATION
  // ============================================================

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // ============================================================
  // SIGNUP SUBMIT
  // ============================================================

  Future<void> _submit() async {
    // Prevent multiple submissions.
    if (_isSubmitting) return;

    // Validate form.
    if (!_formKey.currentState!.validate()) return;

    // Check callback.
    if (widget.onSignUp == null) return;

    // Show loading immediately.
    setState(() {
      _isSubmitting = true;
    });

    try {
      // Wait until signup API completes.
      await widget.onSignUp!(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: _addressController.text.trim(),
        password: _passwordController.text,
      );
    } finally {
      // Hide loading if this page is still active.
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // ============================================================
  // LOGIN NAVIGATION
  // ============================================================

  void _openLoginPage() {
    if (_isSubmitting) return;

    if (widget.onLogin != null) {
      widget.onLogin!.call();
      return;
    }

    Navigator.of(context).pop();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF142B52),
              Color(0xFF2857A4),
              Color(0xFF5488DB),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Background decoration
              const Positioned(
                top: -90,
                right: -60,
                child: _DecorativeCircle(size: 250),
              ),

              const Positioned(
                bottom: -110,
                left: -80,
                child: _DecorativeCircle(size: 290),
              ),

              // Signup form
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 470),
                    child: _buildSignUpCard(),
                  ),
                ),
              ),

              // ==================================================
              // LOADING OVERLAY
              // ==================================================

              if (_isSubmitting)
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
                                const SizedBox(
                                  width: 45,
                                  height: 45,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 4,
                                    valueColor:
                                        AlwaysStoppedAnimation<Color>(
                                      _blue,
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 20),

                                const Text(
                                  'Creating your account...',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _navy,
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
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SIGNUP CARD
  // ============================================================

  Widget _buildSignUpCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(30, 28, 30, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF081A36).withOpacity(0.25),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 15),

            const Text(
              'Create account',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _navy,
                fontSize: 27,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'Enter your details to get started',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 26),

            // FULL NAME
            _buildLabel('Full name'),

            _buildTextField(
              controller: _nameController,
              hint: 'Your name',
              prefixIcon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _requiredValidator(value, 'Name'),
            ),

            // EMAIL
            _buildLabel('Email address'),

            _buildTextField(
              controller: _emailController,
              hint: 'you@example.com',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              validator: (value) {
                final error = _requiredValidator(value, 'Email');

                if (error != null) return error;

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value!.trim())) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            // PHONE
            _buildLabel('Phone number'),

            _buildTextField(
              controller: _phoneController,
              hint: 'Your phone number',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _requiredValidator(value, 'Phone number'),
            ),

            // ADDRESS
            _buildLabel('Address'),

            _buildTextField(
              controller: _addressController,
              hint: 'Your address',
              prefixIcon: Icons.location_on_outlined,
              keyboardType: TextInputType.streetAddress,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _requiredValidator(value, 'Address'),
            ),

            // PASSWORD
            _buildLabel('Password'),

            _buildTextField(
              controller: _passwordController,
              hint: 'At least 8 characters',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: !_passwordVisible,
              textInputAction: TextInputAction.next,
              suffixIcon: IconButton(
                tooltip: _passwordVisible
                    ? 'Hide password'
                    : 'Show password',
                onPressed: _isSubmitting
                    ? null
                    : () {
                        setState(() {
                          _passwordVisible = !_passwordVisible;
                        });
                      },
                icon: Icon(
                  _passwordVisible
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: _muted,
                  size: 20,
                ),
              ),
              validator: (value) {
                final error = _requiredValidator(value, 'Password');

                if (error != null) return error;

                if (value!.length < 8) {
                  return 'Password must be at least 8 characters';
                }

                return null;
              },
            ),

            // CONFIRM PASSWORD
            _buildLabel('Confirm password'),

            _buildTextField(
              controller: _confirmPasswordController,
              hint: 'Enter your password again',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: !_confirmPasswordVisible,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) {
                _submit();
              },
              suffixIcon: IconButton(
                tooltip: _confirmPasswordVisible
                    ? 'Hide password'
                    : 'Show password',
                onPressed: _isSubmitting
                    ? null
                    : () {
                        setState(() {
                          _confirmPasswordVisible =
                              !_confirmPasswordVisible;
                        });
                      },
                icon: Icon(
                  _confirmPasswordVisible
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  color: _muted,
                  size: 20,
                ),
              ),
              validator: (value) {
                final error = _requiredValidator(
                  value,
                  'Confirm password',
                );

                if (error != null) return error;

                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }

                return null;
              },
            ),

            const SizedBox(height: 22),

            // ==================================================
            // CREATE ACCOUNT BUTTON
            // ==================================================

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  disabledBackgroundColor: _blue.withOpacity(0.7),
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        width: 23,
                        height: 23,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Create account',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 9),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 19,
                          ),
                        ],
                      ),
              ),
            ),

            const SizedBox(height: 22),

            // DIVIDER
            const Row(
              children: [
                Expanded(
                  child: Divider(color: Color(0xFFE7EBF1)),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'OR SIGN UP WITH',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(color: Color(0xFFE7EBF1)),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // GOOGLE SIGNUP
            SizedBox(
              height: 50,
              child: OutlinedButton(
                onPressed: _isSubmitting
                    ? null
                    : widget.onGoogleSignUp,
                style: OutlinedButton.styleFrom(
                  foregroundColor: _navy,
                  side: const BorderSide(
                    color: Color(0xFFE1E6EF),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _GoogleMark(),
                    SizedBox(width: 10),
                    Text(
                      'Continue with Google',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 22),

            // LOGIN NAVIGATION
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Already have an account? ',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 13,
                  ),
                ),

                TextButton(
                  onPressed: _isSubmitting
                      ? null
                      : _openLoginPage,
                  style: TextButton.styleFrom(
                    foregroundColor: _blue,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize:
                        MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Sign in',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BRAND MARK
  // ============================================================

  Widget _buildBrandMark() {
    return Center(
      child: Container(
        width: 54,
        height: 54,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [
              Color(0xFF4D84E5),
              Color(0xFF2857A4),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(17),
          boxShadow: [
            BoxShadow(
              color: _blue.withOpacity(0.25),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: const Icon(
          Icons.person_add_alt_1_rounded,
          color: Colors.white,
          size: 27,
        ),
      ),
    );
  }

  // ============================================================
  // FORM LABEL
  // ============================================================

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 14,
        bottom: 7,
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: _navy,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  // ============================================================
  // TEXT FIELD
  // ============================================================

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    void Function(String)? onFieldSubmitted,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
      enabled: !_isSubmitting,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: Color(0xFFAAB3C1),
          fontSize: 13,
        ),
        prefixIcon: Icon(
          prefixIcon,
          color: _muted,
          size: 20,
        ),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: const Color(0xFFF8FAFD),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE4E9F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFE4E9F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: _blue,
            width: 1.5,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFD94B55),
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(
            color: Color(0xFFD94B55),
            width: 1.5,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// GOOGLE MARK
// ============================================================

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 21,
      height: 21,
      child: Center(
        child: Text(
          'G',
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontSize: 21,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

// ============================================================
// DECORATIVE CIRCLE
// ============================================================

class _DecorativeCircle extends StatelessWidget {
  const _DecorativeCircle({
    required this.size,
  });

  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.06),
        ),
      ),
    );
  }
}
