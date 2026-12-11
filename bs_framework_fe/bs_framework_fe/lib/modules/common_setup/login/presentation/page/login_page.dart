
import 'package:flutter/material.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_registration_page.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/login/presentation/page/signup_page.dart';

typedef LoginCallback = Future<void> Function(
  String email,
  String password,
);

class LoginPage extends StatefulWidget {
  const LoginPage({
    super.key,
    this.onLogin,
    this.onGoogleLogin,
    this.onCreateAccount,
    this.onMerchantRegistration,
  });

  final LoginCallback? onLogin;
  final VoidCallback? onGoogleLogin;
  final VoidCallback? onCreateAccount;
  final VoidCallback? onMerchantRegistration;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _passwordVisible = false;
  bool _isSubmitting = false;

  static const Color _navy = Color(0xFF142B52);
  static const Color _blue = Color(0xFF3169D4);
  static const Color _muted = Color(0xFF76839A);

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOGIN SUBMIT
  // ============================================================

  Future<void> _submitLogin() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    if (widget.onLogin == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Login callback is not configured.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.onLogin!.call(
        _emailController.text.trim(),
        _passwordController.text,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Login failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  // ============================================================
  // SIGNUP NAVIGATION
  // ============================================================

  void _openSignUp() {
    if (_isSubmitting) return;

    if (widget.onCreateAccount != null) {
      widget.onCreateAccount!.call();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const SignUpPage(),
      ),
    );
  }

  // ============================================================
  // MERCHANT REGISTRATION NAVIGATION
  // ============================================================

  void _openMerchantRegistration() {
    if (_isSubmitting) return;

    if (widget.onMerchantRegistration != null) {
      widget.onMerchantRegistration!.call();
      return;
    }

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MerchantRegistrationPage(
          gatewayId: 1,
          apiService: MerchantApiService(
            baseUrl: 'http://127.0.0.1:8000',
          ),
        ),
      ),
    );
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
              
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 430,
                    ),
                    child: _buildLoginCard(),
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
  // LOGIN CARD
  // ============================================================

  Widget _buildLoginCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(30, 32, 30, 26),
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
            const SizedBox(height: 8),

            const Text(
              'Sign In to your Account',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color.fromARGB(255, 9, 10, 12),
                fontSize: 20,
                height: 1.4,
              ),
            ),

            const SizedBox(height: 30),

            // EMAIL LABEL
            const _FieldLabel('Email address'),

            const SizedBox(height: 8),

            // EMAIL FIELD
            TextFormField(
              controller: _emailController,
              enabled: !_isSubmitting,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [
                AutofillHints.email,
              ],
              decoration: _inputDecoration(
                hint: 'you@example.com',
                prefixIcon: Icons.mail_outline_rounded,
              ),
              validator: (value) {
                final email = value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter your email';
                }

                if (!RegExp(
                  r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                ).hasMatch(email)) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            // PASSWORD LABEL
            const _FieldLabel('Password'),

            const SizedBox(height: 8),

            // PASSWORD FIELD
            TextFormField(
              controller: _passwordController,
              enabled: !_isSubmitting,
              obscureText: !_passwordVisible,
              textInputAction: TextInputAction.done,
              autofillHints: const [
                AutofillHints.password,
              ],
              onFieldSubmitted: (_) => _submitLogin(),
              decoration: _inputDecoration(
                hint: 'Enter your password',
                prefixIcon: Icons.lock_outline_rounded,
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
                    size: 21,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your password';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),

            // ==================================================
            // LOGIN BUTTON WITH ANIMATED LOADING
            // Same button style as SignUpPage
            // ==================================================

            SizedBox(
              height: 54,
              child: ElevatedButton(
                onPressed: _isSubmitting ? null : _submitLogin,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _blue,
                  disabledBackgroundColor: _blue,
                  foregroundColor: Colors.white,
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _isSubmitting
                      ? const Row(
                          key: ValueKey('login_loading'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Logging in...',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        )
                      : const Row(
                          key: ValueKey('login_button'),
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Log In',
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
            ),

            const SizedBox(height: 24),

            // DIVIDER
            const Row(
              children: [
                Expanded(
                  child: Divider(
                    color: Color(0xFFE7EBF1),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  child: Text(
                    'OR CONTINUE WITH',
                    style: TextStyle(
                      color: _muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                ),
                Expanded(
                  child: Divider(
                    color: Color(0xFFE7EBF1),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // GOOGLE LOGIN BUTTON
            SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: _isSubmitting
                    ? null
                    : widget.onGoogleLogin,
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
                    SizedBox(width: 11),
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

            const SizedBox(height: 26),

            // SIGNUP LINK
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'New here? ',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 14,
                  ),
                ),
                TextButton(
                  onPressed: _isSubmitting ? null : _openSignUp,
                  style: TextButton.styleFrom(
                    foregroundColor: _blue,
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text(
                    'Create an account',
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            const Divider(
              color: Color(0xFFE7EBF1),
            ),

            const SizedBox(height: 14),

            // MERCHANT REGISTRATION LINK
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                const Text(
                  'Have a business? ',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 13,
                  ),
                ),
                InkWell(
                  onTap: _isSubmitting
                      ? null
                      : _openMerchantRegistration,
                  borderRadius: BorderRadius.circular(5),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      'Merchant registration',
                      style: TextStyle(
                        color: _blue,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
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
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: Color(0xFFAAB3C1),
        fontSize: 14,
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
        horizontal: 16,
        vertical: 17,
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
    );
  }
}

// ============================================================
// FIELD LABEL
// ============================================================

class _FieldLabel extends StatelessWidget {
  const _FieldLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF142B52),
        fontSize: 13,
        fontWeight: FontWeight.w700,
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
