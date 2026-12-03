/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_registration_form.dart
Purpose      : Merchant registration form based on the Django Merchant model.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/material.dart';

class MerchantRegistrationForm extends StatefulWidget {
  const MerchantRegistrationForm({
    super.key,
    required this.onSubmit,
    this.isLoading = false,
    this.errorMessage,
  });

  final void Function({
    required String shopName,
    required String ownerName,
    required String businessName,
    required String email,
    required String address,
    required String phone,
    required String companyRegistrationNo,
    required String password,
  }) onSubmit;

  final bool isLoading;
  final String? errorMessage;

  @override
  State<MerchantRegistrationForm> createState() =>
      _MerchantRegistrationFormState();
}

class _MerchantRegistrationFormState extends State<MerchantRegistrationForm> {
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

  String? _requiredValidator(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSubmit(
      shopName: _shopNameController.text.trim(),
      ownerName: _ownerNameController.text.trim(),
      businessName: _businessNameController.text.trim(),
      email: _emailController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      companyRegistrationNo: _registrationNumberController.text.trim(),
      password: _passwordController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Merchant Registration',
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF242A35),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Register your business account',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 24),

          _field(
            controller: _shopNameController,
            label: 'Shop name',
            validator: (value) => _requiredValidator(value, 'Shop name'),
          ),
          _field(
            controller: _ownerNameController,
            label: 'Owner name',
            validator: (value) => _requiredValidator(value, 'Owner name'),
          ),
          _field(
            controller: _businessNameController,
            label: 'Business name',
            validator: (value) => _requiredValidator(value, 'Business name'),
          ),
          _field(
            controller: _emailController,
            label: 'Email',
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final requiredError = _requiredValidator(value, 'Email');
              if (requiredError != null) return requiredError;
              if (!value!.trim().contains('@')) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          _field(
            controller: _registrationNumberController,
            label: 'Company registration number',
            validator: (value) =>
                _requiredValidator(value, 'Company registration number'),
          ),
          _field(
            controller: _addressController,
            label: 'Address',
            keyboardType: TextInputType.streetAddress,
            validator: (value) => _requiredValidator(value, 'Address'),
          ),
          _field(
            controller: _phoneController,
            label: 'Phone number',
            keyboardType: TextInputType.phone,
            validator: (value) => _requiredValidator(value, 'Phone number'),
          ),
          _field(
            controller: _passwordController,
            label: 'Password',
            obscureText: !_passwordVisible,
            suffixIcon: IconButton(
              tooltip: _passwordVisible ? 'Hide password' : 'Show password',
              icon: Icon(
                _passwordVisible ? Icons.visibility : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() => _passwordVisible = !_passwordVisible);
              },
            ),
            validator: (value) {
              final requiredError = _requiredValidator(value, 'Password');
              if (requiredError != null) return requiredError;
              if (value!.length < 12) {
                return 'Password must be at least 12 characters';
              }
              return null;
            },
          ),
          _field(
            controller: _confirmPasswordController,
            label: 'Confirm password',
            obscureText: !_confirmPasswordVisible,
            suffixIcon: IconButton(
              tooltip: _confirmPasswordVisible
                  ? 'Hide password'
                  : 'Show password',
              icon: Icon(
                _confirmPasswordVisible
                    ? Icons.visibility
                    : Icons.visibility_off,
              ),
              onPressed: () {
                setState(() {
                  _confirmPasswordVisible = !_confirmPasswordVisible;
                });
              },
            ),
            validator: (value) {
              final requiredError =
                  _requiredValidator(value, 'Confirm password');
              if (requiredError != null) return requiredError;
              if (value != _passwordController.text) {
                return 'Passwords do not match';
              }
              return null;
            },
          ),

          if (widget.errorMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              widget.errorMessage!,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.error,
              ),
            ),
          ],

          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: widget.isLoading ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4478),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              child: widget.isLoading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'REGISTER',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: suffixIcon,
        ),
      ),
    );
  }
}