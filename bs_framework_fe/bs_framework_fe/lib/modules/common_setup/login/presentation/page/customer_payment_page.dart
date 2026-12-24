
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'customer_cart.dart';

class CustomerPaymentPage extends StatefulWidget {
  const CustomerPaymentPage({super.key});

  @override
  State<CustomerPaymentPage> createState() =>
      _CustomerPaymentPageState();
}

class _CustomerPaymentPageState extends State<CustomerPaymentPage> {
  static const Color primaryColor = Color(0xFF0D6EFD);

  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();

  final _cardNumberController = TextEditingController();
  final _cardHolderController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  String? selectedPaymentMethod;

  bool isProcessing = false;
  bool isProfileLoading = true;
  bool isProfileLoaded = false;
  String? profileError;

  CustomerCart get cart => CustomerCart.instance;

  @override
  void initState() {
    super.initState();
    _loadCustomerProfile();
  }

  Future<void> _loadCustomerProfile() async {
    if (mounted) {
      setState(() {
        isProfileLoading = true;
        profileError = null;
        isProfileLoaded = false;
      });
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('customer_auth_token');

      if (token == null || token.trim().isEmpty) {
        throw Exception('Login session not found. Please login again.');
      }

      final dio = Dio(
        BaseOptions(
          baseUrl: 'http://127.0.0.1:8000',
          connectTimeout: const Duration(seconds: 15),
          receiveTimeout: const Duration(seconds: 15),
          headers: {
            'Accept': 'application/json',
            'Authorization': 'Bearer $token',
          },
        ),
      );

      final response = await dio.get('/api/auth/me/');
      final responseData = response.data;

      if (responseData is! Map) {
        throw Exception('Invalid profile response from server.');
      }

      final user = responseData['user'];
      final profile = user is Map ? user['profile'] : null;

      if (profile is! Map) {
        throw Exception('Customer profile information was not found.');
      }

      _nameController.text = (profile['name'] ?? '').toString();
      _emailController.text = (profile['email'] ?? '').toString();
      _phoneController.text = (profile['phone'] ?? '').toString();
      _addressController.text = (profile['address'] ?? '').toString();

      if (_nameController.text.trim().isEmpty ||
          _emailController.text.trim().isEmpty) {
        throw Exception('Customer name or email is missing in the profile.');
      }

      if (!mounted) return;
      setState(() {
        isProfileLoaded = true;
        isProfileLoading = false;
        profileError = null;
      });
    } on DioException catch (e) {
      if (!mounted) return;
      setState(() {
        isProfileLoading = false;
        profileError = e.response?.statusCode == 401
            ? 'Login session expired. Please login again.'
            : 'Unable to load your profile. Please try again.';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isProfileLoading = false;
        profileError = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cardNumberController.dispose();
    _cardHolderController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String formatPrice(num price) {
    final value = price.toInt().toString();

    final formatted = value.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => ',',
    );

    return 'MMK $formatted';
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void selectPaymentMethod(String method) {
    setState(() {
      selectedPaymentMethod = method;
    });
  }

  void payNow() {
    if (!isProfileLoaded) {
      showMessage('Customer profile is not loaded. Please try again.');
      return;
    }

    if (cart.items.value.isEmpty) {
      showMessage('Your cart is empty.');
      return;
    }

    if (selectedPaymentMethod == null) {
      showMessage('Please select a payment method.');
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (selectedPaymentMethod == 'card') {
      final cardNumber =
          _cardNumberController.text.replaceAll(' ', '');

      if (cardNumber.length < 12 ||
          _cardHolderController.text.trim().isEmpty ||
          _expiryController.text.trim().isEmpty ||
          _cvvController.text.trim().length < 3) {
        showMessage('Please enter valid card information.');
        return;
      }
    }

    // Demo only. Real payment processing is not connected.
    showDialog(
      context: context,
      builder: (dialogContext) {
        final colors = Theme.of(context).colorScheme;

        return AlertDialog(
          backgroundColor: colors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          icon: Icon(
            Icons.info_outline,
            color: colors.primary,
            size: 42,
          ),
          title: Text(
            'Payment UI Demo',
            style: TextStyle(
              color: colors.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            'Real payment processing is not connected yet.\n\n'
            'Please connect a secure payment provider before '
            'accepting real payments.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: colors.onSurfaceVariant,
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colors.surface,
      appBar: AppBar(
        toolbarHeight: 54,
        title: Text(
          'Checkout',
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: ValueListenableBuilder<List<CustomerCartItem>>(
        valueListenable: cart.items,
        builder: (context, items, child) {
          if (items.isEmpty) {
            return _buildEmptyCart();
          }

          return Form(
            key: _formKey,
            child: Column(
              children: [
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      return ScrollConfiguration(
                        behavior: const ScrollBehavior().copyWith(
                          scrollbars: false,
                        ),
                        child: SingleChildScrollView(
                          physics: const ClampingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(
                            18,
                            5,
                            18,
                            16,
                          ),
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Column(
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: [
                                _buildHeader(),
                                const SizedBox(height: 13),

                                _buildProductSummary(),
                                const SizedBox(height: 17),

                                _buildSectionTitle(
                                  Icons.person_outline,
                                  'Personal Details',
                                ),
                                const SizedBox(height: 10),

                                _buildPersonalDetails(
                                  constraints.maxWidth,
                                ),
                                const SizedBox(height: 17),

                                _buildSectionTitle(
                                  Icons.payment_outlined,
                                  'Payment Method',
                                ),
                                const SizedBox(height: 10),

                                _buildPaymentMethods(),

                                AnimatedSize(
                                  duration: const Duration(
                                    milliseconds: 300,
                                  ),
                                  curve: Curves.easeInOut,
                                  alignment: Alignment.topCenter,
                                  child:
                                      _buildSelectedPaymentDetails(),
                                ),

                                const SizedBox(height: 14),

                                _buildOrderSummary(),

                                const SizedBox(height: 10),

                                Text(
                                  'Demo UI only. Real payment processing '
                                  'is not connected.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 10,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                _buildPayButton(),
              ],
            ),
          );
        },
      ),
    );
  }

  // HEADER

  Widget _buildHeader() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 13,
      ),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.primary.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: colors.primary,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(
              Icons.shopping_bag_outlined,
              color: colors.onPrimary,
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Complete Your Order',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Review your details and select payment',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // PRODUCT SUMMARY

  Widget _buildProductSummary() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            color: colors.primary,
            size: 22,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Your Products',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${cart.items.value.length} product(s) · '
                  '${cart.totalItems} item(s)',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            formatPrice(cart.totalAmount),
            style: const TextStyle(
              color: primaryColor,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  // SECTION TITLE

  Widget _buildSectionTitle(
    IconData icon,
    String title,
  ) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(
          icon,
          color: colors.primary,
          size: 19,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // PERSONAL DETAILS - loaded from the logged-in customer's profile.

  Widget _buildPersonalDetails(double availableWidth) {
    final colors = Theme.of(context).colorScheme;

    if (isProfileLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.outlineVariant),
        ),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2.2),
          ),
        ),
      );
    }

    if (!isProfileLoaded) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: colors.errorContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.error.withValues(alpha: 0.35)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              profileError ?? 'Unable to load customer profile.',
              style: TextStyle(color: colors.error, fontSize: 12),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _loadCustomerProfile,
                icon: const Icon(Icons.refresh, size: 16),
                label: const Text('Retry'),
              ),
            ),
          ],
        ),
      );
    }

    final isWide = availableWidth >= 600;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          if (isWide)
            Row(
              children: [
                Expanded(
                  child: _personalField(
                    controller: _nameController,
                    label: 'Full Name',
                    hint: 'Customer name',
                    icon: Icons.person_outline,
                    readOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _personalField(
                    controller: _emailController,
                    label: 'Email Address',
                    hint: 'Customer email',
                    icon: Icons.email_outlined,
                    readOnly: true,
                  ),
                ),
              ],
            )
          else ...[
            _personalField(
              controller: _nameController,
              label: 'Full Name',
              hint: 'Customer name',
              icon: Icons.person_outline,
              readOnly: true,
            ),
            const SizedBox(height: 9),
            _personalField(
              controller: _emailController,
              label: 'Email Address',
              hint: 'Customer email',
              icon: Icons.email_outlined,
              readOnly: true,
            ),
          ],
          const SizedBox(height: 9),
          if (isWide)
            Row(
              children: [
                Expanded(
                  child: _personalField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    hint: 'Customer phone',
                    icon: Icons.phone_outlined,
                    readOnly: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _personalField(
                    controller: _addressController,
                    label: 'Address',
                    hint: 'Customer address',
                    icon: Icons.location_on_outlined,
                    readOnly: true,
                  ),
                ),
              ],
            )
          else ...[
            _personalField(
              controller: _phoneController,
              label: 'Phone Number',
              hint: 'Customer phone',
              icon: Icons.phone_outlined,
              readOnly: true,
            ),
            const SizedBox(height: 9),
            _personalField(
              controller: _addressController,
              label: 'Address',
              hint: 'Customer address',
              icon: Icons.location_on_outlined,
              readOnly: true,
            ),
          ],
          const SizedBox(height: 7),
          Row(
            children: [
              Icon(Icons.lock_outline, size: 13, color: colors.onSurfaceVariant),
              const SizedBox(width: 5),
              Text(
                'Using your logged-in profile information',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _personalField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool readOnly = false,
    String? Function(String?)? validator,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          readOnly: readOnly,
          enableInteractiveSelection: !readOnly,
          validator: validator,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 13,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
            ),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
            filled: true,
            fillColor: colors.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: colors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: primaryColor,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // PAYMENT METHODS

  Widget _buildPaymentMethods() {
    return Row(
      children: [
        Expanded(
          child: _paymentMethodCard(
            method: 'card',
            title: 'Credit Card',
            subtitle: 'Visa / Mastercard',
            icon: Icons.credit_card_rounded,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _paymentMethodCard(
            method: 'mmqr',
            title: 'MMQR',
            subtitle: 'Scan QR to pay',
            icon: Icons.qr_code_2_rounded,
          ),
        ),
      ],
    );
  }

  Widget _paymentMethodCard({
    required String method,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final colors = Theme.of(context).colorScheme;
    final isSelected = selectedPaymentMethod == method;

    return InkWell(
      onTap: () => selectPaymentMethod(method),
      borderRadius: BorderRadius.circular(12),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? colors.primary.withValues(alpha: 0.08)
              : colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? colors.primary
                : colors.outlineVariant,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: colors.primary,
              size: 25,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              isSelected
                  ? Icons.check_circle
                  : Icons.circle_outlined,
              color: isSelected
                  ? colors.primary
                  : colors.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  // EXPAND SELECTED PAYMENT DETAILS

  Widget _buildSelectedPaymentDetails() {
    if (selectedPaymentMethod == 'card') {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: _buildCardInformation(),
      );
    }

    if (selectedPaymentMethod == 'mmqr') {
      return Padding(
        padding: const EdgeInsets.only(top: 12),
        child: _buildMMQRInformation(),
      );
    }

    return const SizedBox.shrink();
  }

  // CREDIT CARD INFORMATION

  Widget _buildCardInformation() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.credit_card_rounded,
                color: colors.primary,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                'Card Information',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.lock_outline,
                color: colors.onSurfaceVariant,
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _cardField(
            controller: _cardHolderController,
            label: 'Card Holder Name',
            hint: 'Name on card',
          ),
          const SizedBox(height: 10),
          _cardField(
            controller: _cardNumberController,
            label: 'Card Number',
            hint: 'Enter card number',
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _cardField(
                  controller: _expiryController,
                  label: 'Expiry Date',
                  hint: 'MM/YY',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _cardField(
                  controller: _cvvController,
                  label: 'CVV',
                  hint: 'CVV',
                  keyboardType: TextInputType.number,
                  obscureText: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            'Demo form only. Do not enter real card details.',
            style: TextStyle(
              color: colors.tertiary,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          obscureText: obscureText,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 12,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
            ),
            filled: true,
            fillColor: colors.surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 11,
              vertical: 11,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(
                color: colors.outlineVariant,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: BorderSide(
                color: colors.outlineVariant,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(9),
              borderSide: const BorderSide(
                color: primaryColor,
                width: 1.4,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // MMQR INFORMATION

  Widget _buildMMQRInformation() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 75,
            height: 75,
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.outlineVariant,
              ),
            ),
            child: Icon(
              Icons.qr_code_2_rounded,
              color: colors.primary,
              size: 57,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'MMQR Payment',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Scan the QR code using your supported banking app.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'QR Code Demo Placeholder',
                  style: TextStyle(
                    color: colors.tertiary,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ORDER SUMMARY

  Widget _buildOrderSummary() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.receipt_long_outlined,
                color: colors.primary,
                size: 19,
              ),
              const SizedBox(width: 8),
              Text(
                'Order Summary',
                style: TextStyle(
                  color: colors.onSurface,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _summaryRow(
            'Total Products',
            '${cart.items.value.length}',
          ),
          const SizedBox(height: 6),
          _summaryRow(
            'Total Quantity',
            '${cart.totalItems}',
          ),
          const SizedBox(height: 10),
          Divider(
            height: 1,
            color: colors.outlineVariant,
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                formatPrice(cart.totalAmount),
                style: const TextStyle(
                  color: primaryColor,
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String title, String value) {
    final colors = Theme.of(context).colorScheme;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 11,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: colors.onSurface,
            fontWeight: FontWeight.w600,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // FIXED PAY BUTTON

  Widget _buildPayButton() {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        18,
        10,
        18,
        12,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(
          top: BorderSide(
            color: colors.outlineVariant,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 46,
          child: ElevatedButton.icon(
            onPressed: isProcessing ? null : payNow,
            icon: const Icon(
              Icons.lock_outline,
              size: 18,
            ),
            label: const Text(
              'Pay Now',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // EMPTY CART

  Widget _buildEmptyCart() {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 60,
              color: colors.onSurfaceVariant,
            ),
            const SizedBox(height: 15),
            Text(
              'Your Cart Is Empty',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add products before checkout.',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
              ),
              child: const Text('Back to Cart'),
            ),
          ],
        ),
      ),
    );
  }
}
