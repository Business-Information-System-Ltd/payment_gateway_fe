/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : merchant_registration.dart
Purpose      : Merchant registration page.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/material.dart';

import '../controller/merchant_registration_controller.dart';
import '../widget/merchant_registration_form.dart';

class MerchantRegistrationPage extends StatefulWidget {
  const MerchantRegistrationPage({
    super.key,
    required this.controller,
    required this.gatewayId,
  });

  final MerchantRegistrationController controller;
  final int gatewayId;

  @override
  State<MerchantRegistrationPage> createState() =>
      _MerchantRegistrationPageState();
}

class _MerchantRegistrationPageState extends State<MerchantRegistrationPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F3),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Card(
                color: Colors.white,
                elevation: 8,
                shadowColor: Colors.black26,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: AnimatedBuilder(
                    animation: widget.controller,
                    builder: (context, _) {
                      return MerchantRegistrationForm(
                        isLoading: widget.controller.isLoading,
                        errorMessage: widget.controller.errorMessage,
                        onSubmit: ({
                          required shopName,
                          required ownerName,
                          required businessName,
                          required email,
                          required address,
                          required phone,
                          required companyRegistrationNo,
                          required password,
                        }) async {
                          final registered =
                              await widget.controller.registerMerchant(
                            gatewayId: widget.gatewayId,
                            shopName: shopName,
                            ownerName: ownerName,
                            businessName: businessName,
                            email: email,
                            address: address,
                            phone: phone,
                            companyRegistrationNo: companyRegistrationNo,
                            password: password,
                          );

                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                registered
                                    ? 'Registration submitted. Your account is pending approval.'
                                    : widget.controller.errorMessage ??
                                        'Registration failed.',
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}