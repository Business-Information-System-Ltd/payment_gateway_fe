/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : payment_dropdown.dart
Purpose      : Provides reusable dropdown fields and payment gateway options.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

Notes        :
- Use Theme.of(context) to support future theme changes.
- Replace sample merchant and customer options with values from your API.

===============================================================================
*/

import 'package:flutter/material.dart';

class PaymentDropdownItem<T> {
  const PaymentDropdownItem({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class PaymentDropdown<T> extends StatelessWidget {
  const PaymentDropdown({
    super.key,
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    this.errorText,
    this.enabled = true,
  });

  final String label;
  final T? value;
  final List<PaymentDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? errorText;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        border: const OutlineInputBorder(),
      ),
      style: theme.textTheme.bodyLarge,
      items: [
        for (final item in items)
          DropdownMenuItem<T>(
            value: item.value,
            child: Text(
              item.label,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      onChanged: enabled ? onChanged : null,
    );
  }
}

/// Ready-to-use payment gateway dropdown configurations.
class PaymentDropdowns {
  PaymentDropdowns._();

  static const merchants = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'merchant_1', label: 'Aung’s Handy Mart'),
    PaymentDropdownItem(value: 'merchant_2', label: 'Mandalay Store'),
  ];

  static const customers = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'customer_1', label: 'Khin Maung'),
    PaymentDropdownItem(value: 'customer_2', label: 'Su Myat'),
  ];

  static const banks = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'aya_bank', label: 'AYA Bank'),
    PaymentDropdownItem(value: 'cb_bank', label: 'CB Bank'),
    PaymentDropdownItem(value: 'kbz_bank', label: 'KBZ Bank'),
  ];

  static const paymentMethods = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'kpay', label: 'KPay'),
    PaymentDropdownItem(value: 'wave_money', label: 'Wave Money'),
    PaymentDropdownItem(value: 'aya_banking', label: 'AYA Banking'),
    PaymentDropdownItem(value: 'mpu_card', label: 'MPU Card'),
    PaymentDropdownItem(
      value: 'cash_on_delivery',
      label: 'Cash on Delivery',
    ),
  ];

  static const paymentStatuses = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'pending', label: 'Pending'),
    PaymentDropdownItem(value: 'processing', label: 'Processing'),
    PaymentDropdownItem(value: 'successful', label: 'Successful'),
    PaymentDropdownItem(value: 'failed', label: 'Failed'),
    PaymentDropdownItem(value: 'cancelled', label: 'Cancelled'),
    PaymentDropdownItem(value: 'refunded', label: 'Refunded'),
  ];

  static const settlementStatuses = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'pending', label: 'Pending'),
    PaymentDropdownItem(value: 'scheduled', label: 'Scheduled'),
    PaymentDropdownItem(value: 'processing', label: 'Processing'),
    PaymentDropdownItem(value: 'completed', label: 'Completed'),
    PaymentDropdownItem(value: 'failed', label: 'Failed'),
  ];

  static const payoutStatuses = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'pending', label: 'Pending'),
    PaymentDropdownItem(value: 'processing', label: 'Processing'),
    PaymentDropdownItem(value: 'paid', label: 'Paid'),
    PaymentDropdownItem(value: 'failed', label: 'Failed'),
  ];

  static const currencies = <PaymentDropdownItem<String>>[
    PaymentDropdownItem(value: 'MMK', label: 'MMK'),
    PaymentDropdownItem(value: 'USD', label: 'USD'),
  ];

  static PaymentDropdown<String> merchant({
    required String? value,
    required ValueChanged<String?> onChanged,
    List<PaymentDropdownItem<String>> items = merchants,
  }) {
    return PaymentDropdown<String>(
      label: 'Merchant',
      value: value,
      items: items,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> customer({
    required String? value,
    required ValueChanged<String?> onChanged,
    List<PaymentDropdownItem<String>> items = customers,
  }) {
    return PaymentDropdown<String>(
      label: 'Customer',
      value: value,
      items: items,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> bank({
    required String? value,
    required ValueChanged<String?> onChanged,
    List<PaymentDropdownItem<String>> items = banks,
  }) {
    return PaymentDropdown<String>(
      label: 'Bank',
      value: value,
      items: items,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> paymentMethod({
    required String? value,
    required ValueChanged<String?> onChanged,
    List<PaymentDropdownItem<String>> items = paymentMethods,
  }) {
    return PaymentDropdown<String>(
      label: 'Payment method',
      value: value,
      items: items,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> paymentStatus({
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return PaymentDropdown<String>(
      label: 'Payment status',
      value: value,
      items: paymentStatuses,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> settlementStatus({
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return PaymentDropdown<String>(
      label: 'Settlement status',
      value: value,
      items: settlementStatuses,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> payoutStatus({
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return PaymentDropdown<String>(
      label: 'Payout status',
      value: value,
      items: payoutStatuses,
      onChanged: onChanged,
    );
  }

  static PaymentDropdown<String> currency({
    required String? value,
    required ValueChanged<String?> onChanged,
  }) {
    return PaymentDropdown<String>(
      label: 'Currency',
      value: value,
      items: currencies,
      onChanged: onChanged,
    );
  }
}