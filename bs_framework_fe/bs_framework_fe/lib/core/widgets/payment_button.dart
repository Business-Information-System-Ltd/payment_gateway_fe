/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : payment_button.dart
 Purpose      : *   Provides a reusable text field with validation error display.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/


import 'package:flutter/material.dart';

class PaymentButtonField extends StatelessWidget {
  const PaymentButtonField({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isOutlined = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isOutlined;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final effectiveOnPressed = enabled ? onPressed : null;

    if (isOutlined) {
      return OutlinedButton.icon(
        onPressed: effectiveOnPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon),
        label: Text(label),
      );
    }

    return ElevatedButton.icon(
      onPressed: effectiveOnPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon),
      label: Text(label),
    );
  }
}

class PaymentButtons {
  PaymentButtons._();

  static PaymentButtonField signUp({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Sign up',
      onPressed: onPressed,
    );
  }

  static PaymentButtonField continueWithGoogle({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Continue with Google',
      onPressed: onPressed,
      icon: Icons.g_mobiledata,
      isOutlined: true,
    );
  }

  static PaymentButtonField logIn({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Log in',
      onPressed: onPressed,
    );
  }

  static PaymentButtonField forgotPassword({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Forgot password?',
      onPressed: onPressed,
      isOutlined: true,
    );
  }

  static PaymentButtonField createAccount({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Create account',
      onPressed: onPressed,
      isOutlined: true,
    );
  }

  static PaymentButtonField merchantRegistration({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Merchant registration',
      onPressed: onPressed,
      isOutlined: true,
    );
  }

  static PaymentButtonField register({
    required VoidCallback onPressed,
  }) {
    return PaymentButtonField(
      label: 'Register',
      onPressed: onPressed,
    );
  }
}