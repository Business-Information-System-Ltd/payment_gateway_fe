
import 'package:flutter/material.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/dto/merchant_registration_request_dto.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/page/merchant_login_page.dart';

class MerchantRegistrationPage extends StatefulWidget {
  const MerchantRegistrationPage({
    super.key,
    required this.apiService,
    this.gatewayId = 1,
  });

  final MerchantApiService apiService;
  final int gatewayId;

  @override
  State<MerchantRegistrationPage> createState() =>
      _MerchantRegistrationPageState();
}

class _MerchantRegistrationPageState
    extends State<MerchantRegistrationPage> {
  final _formKey = GlobalKey<FormState>();

  final _shopNameController = TextEditingController();
  final _ownerNameController = TextEditingController();
  final _businessNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _registrationNumberController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;
  bool _isSubmitting = false;

  static const Color _navy = Color(0xFF142B52);
  static const Color _blue = Color(0xFF3169D4);
  static const Color _muted = Color(0xFF76839A);

  @override
  void dispose() {
    _shopNameController.dispose();
    _ownerNameController.dispose();
    _businessNameController.dispose();
    _emailController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _registrationNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }

    return null;
  }

  // ============================================================
  // MERCHANT REGISTRATION API
  // ============================================================

  Future<void> _submit() async {
    if (_isSubmitting) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      final request = MerchantRegistrationRequestDto(
        gatewayId: widget.gatewayId,
        shopName: _shopNameController.text.trim(),
        ownerName: _ownerNameController.text.trim(),
        businessName: _businessNameController.text.trim(),
        email: _emailController.text.trim(),
        address: _addressController.text.trim(),
        phone: _phoneController.text.trim(),
        companyRegistrationNo:
            _registrationNumberController.text.trim(),
        password: _passwordController.text,
      );

      // Call registration API.
      await widget.apiService.createMerchant(request);

      if (!mounted) return;

      // Registration success.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Registration successful. Please login.',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );

      // Navigate to Merchant Login Page.
      // pushReplacement prevents returning to registration page.
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => MerchantLoginPage(
            apiService: widget.apiService,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration failed: $error'),
          backgroundColor: Colors.red.shade700,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 4),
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
  // OPEN MERCHANT LOGIN
  // ============================================================

  void _openMerchantLogin() {
    if (_isSubmitting) return;

    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MerchantLoginPage(
          apiService: widget.apiService,
        ),
      ),
    );
  }

  // ============================================================
  // MAIN BUILD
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
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(22),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 470,
                    ),
                    child: _buildRegistrationCard(),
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
  // REGISTRATION CARD
  // ============================================================

  Widget _buildRegistrationCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(30, 28, 30, 26),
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
            _buildBrandMark(),

            const SizedBox(height: 18),

            const Text(
              'Merchant Registration',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _navy,
                fontSize: 25,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),

            const SizedBox(height: 7),

            const Text(
              'Register your business account',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _muted,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 24),

            // SHOP NAME
            _buildLabel('Shop name'),
            _buildTextField(
              controller: _shopNameController,
              hint: 'Enter shop name',
              prefixIcon: Icons.storefront_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _required(value, 'Shop name'),
            ),

            // OWNER NAME
            _buildLabel('Owner name'),
            _buildTextField(
              controller: _ownerNameController,
              hint: 'Enter owner name',
              prefixIcon: Icons.person_outline_rounded,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _required(value, 'Owner name'),
            ),

            // BUSINESS NAME
            _buildLabel('Business name'),
            _buildTextField(
              controller: _businessNameController,
              hint: 'Enter business name',
              prefixIcon: Icons.business_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _required(value, 'Business name'),
            ),

            // REGISTRATION NUMBER
            _buildLabel('Company registration number'),
            _buildTextField(
              controller: _registrationNumberController,
              hint: 'Enter registration number',
              prefixIcon: Icons.badge_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) => _required(
                value,
                'Company registration number',
              ),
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
                final error = _required(value, 'Email');

                if (error != null) return error;

                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(value!.trim())) {
                  return 'Enter a valid email address';
                }

                return null;
              },
            ),

            // ADDRESS
            _buildLabel('Address'),
            _buildTextField(
              controller: _addressController,
              hint: 'Enter business address',
              prefixIcon: Icons.location_on_outlined,
              keyboardType: TextInputType.streetAddress,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _required(value, 'Address'),
            ),

            // PHONE
            _buildLabel('Phone number'),
            _buildTextField(
              controller: _phoneController,
              hint: 'Enter phone number',
              prefixIcon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) =>
                  _required(value, 'Phone number'),
            ),

            // PASSWORD
            _buildLabel('Password'),
            _buildTextField(
              controller: _passwordController,
              hint: 'At least 8 characters',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: !_passwordVisible,
              textInputAction: TextInputAction.next,
              suffixIcon: _visibilityButton(
                visible: _passwordVisible,
                onPressed: () {
                  setState(() {
                    _passwordVisible = !_passwordVisible;
                  });
                },
              ),
              validator: (value) {
                final error = _required(value, 'Password');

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
              hint: 'Re-enter your password',
              prefixIcon: Icons.lock_outline_rounded,
              obscureText: !_confirmPasswordVisible,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              suffixIcon: _visibilityButton(
                visible: _confirmPasswordVisible,
                onPressed: () {
                  setState(() {
                    _confirmPasswordVisible =
                        !_confirmPasswordVisible;
                  });
                },
              ),
              validator: (value) {
                final error =
                    _required(value, 'Confirm password');

                if (error != null) return error;

                if (value != _passwordController.text) {
                  return 'Passwords do not match';
                }

                return null;
              },
            ),

            const SizedBox(height: 24),

            // REGISTER BUTTON WITH LOADING
            _buildRegisterButton(),

            const SizedBox(height: 12),

            // LOGIN NAVIGATION
            TextButton(
              onPressed:
                  _isSubmitting ? null : _openMerchantLogin,
              child: const Text(
                'Already registered? Sign in',
                style: TextStyle(
                  color: _blue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // REGISTER BUTTON
  // ============================================================

  Widget _buildRegisterButton() {
    return SizedBox(
      height: 54,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submit,
        style: ElevatedButton.styleFrom(
          backgroundColor: _blue,
          disabledBackgroundColor: _blue.withOpacity(0.75),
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
                  key: ValueKey('register_loading'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Creating account...',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : const Text(
                  'REGISTER',
                  key: ValueKey('register'),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                  ),
                ),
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
          Icons.storefront_rounded,
          color: Colors.white,
          size: 27,
        ),
      ),
    );
  }

  // ============================================================
  // FIELD LABEL
  // ============================================================

  Widget _buildLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        top: 13,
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
      enabled: !_isSubmitting,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      obscureText: obscureText,
      validator: validator,
      onFieldSubmitted: onFieldSubmitted,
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
      ),
    );
  }

  // ============================================================
  // PASSWORD VISIBILITY
  // ============================================================

  Widget _visibilityButton({
    required bool visible,
    required VoidCallback onPressed,
  }) {
    return IconButton(
      tooltip: visible ? 'Hide password' : 'Show password',
      onPressed: _isSubmitting ? null : onPressed,
      icon: Icon(
        visible
            ? Icons.visibility_off_rounded
            : Icons.visibility_rounded,
        color: _muted,
      ),
    );
  }
}

// ============================================================
// DECORATIVE BACKGROUND CIRCLE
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
