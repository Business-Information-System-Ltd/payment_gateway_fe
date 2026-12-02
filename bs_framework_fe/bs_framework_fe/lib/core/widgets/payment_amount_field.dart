/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : payment_amount_field.dart
Purpose      : Provides reusable amount input and dashboard amount display.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

Notes        :
- Uses Theme.of(context) to support future theme changes.
- Currency options can be replaced with values from your API.

===============================================================================
*/

import 'package:flutter/material.dart';

class PaymentAmountField extends StatelessWidget {
  const PaymentAmountField({
    super.key,
    required this.amountController,
    required this.currency,
    required this.currencies,
    required this.onCurrencyChanged,
    this.validator,
    this.enabled = true,
  });

  final TextEditingController amountController;
  final String? currency;
  final List<String> currencies;
  final ValueChanged<String?> onCurrencyChanged;
  final String? Function(String?)? validator;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: TextFormField(
            controller: amountController,
            enabled: enabled,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: validator,
            decoration: InputDecoration(
              labelText: 'Amount',
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 120,
          child: DropdownButtonFormField<String>(
            initialValue: currency,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: 'Currency',
              border: const OutlineInputBorder(),
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
            ),
            items: currencies
                .map(
                  (code) => DropdownMenuItem<String>(
                    value: code,
                    child: Text(code),
                  ),
                )
                .toList(),
            onChanged: enabled ? onCurrencyChanged : null,
          ),
        ),
      ],
    );
  }
}

/// Read-only dashboard amount display.
class PaymentAmountDisplay extends StatelessWidget {
  const PaymentAmountDisplay({
    super.key,
    required this.title,
    required this.amount,
    required this.currency,
    this.icon,
  });

  final String title;
  final String amount;
  final String currency;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: ListTile(
        leading: icon == null ? null : Icon(icon),
        title: Text(title, style: theme.textTheme.bodyMedium),
        subtitle: Text(
          '$amount $currency',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

/// Preset admin dashboard amount displays.
class PaymentAmountDisplays {
  PaymentAmountDisplays._();

  static PaymentAmountDisplay totalCustomerPayments({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Total customer payments',
      amount: amount,
      currency: currency,
      icon: Icons.payments_outlined,
    );
  }

  static PaymentAmountDisplay awaitingSettlement({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Awaiting settlement',
      amount: amount,
      currency: currency,
      icon: Icons.schedule,
    );
  }

  static PaymentAmountDisplay availableForPayout({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Available for payout',
      amount: amount,
      currency: currency,
      icon: Icons.account_balance_wallet_outlined,
    );
  }

  static PaymentAmountDisplay totalProviderFees({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Total provider fees',
      amount: amount,
      currency: currency,
      icon: Icons.receipt_long_outlined,
    );
  }

  static PaymentAmountDisplay totalPlatformFees({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Total platform fees',
      amount: amount,
      currency: currency,
      icon: Icons.account_balance_outlined,
    );
  }

  static PaymentAmountDisplay totalRefunds({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Total refunds',
      amount: amount,
      currency: currency,
      icon: Icons.currency_exchange,
    );
  }

  static PaymentAmountDisplay netPayouts({
    required String amount,
    required String currency,
  }) {
    return PaymentAmountDisplay(
      title: 'Net payouts',
      amount: amount,
      currency: currency,
      icon: Icons.account_balance,
    );
  }
}