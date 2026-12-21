/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : app_text_field.dart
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

class PaymentAppDropdownItem<T> {
  const PaymentAppDropdownItem({
    required this.value,
    required this.label,
  });

  final T value;
  final String label;
}

class PaymentAppDropdown<T> extends StatelessWidget {
  const PaymentAppDropdown({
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
  final List<PaymentAppDropdownItem<T>> items;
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

/// Payment gateway dropdown options.
/// Replace merchant and customer sample data with values from your API.
class PaymentDropdownOptions {
  PaymentDropdownOptions._();

  static const merchants = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(
      value: 'merchant_1',
      label: 'Aung’s Handy Mart',
    ),
    PaymentAppDropdownItem(
      value: 'merchant_2',
      label: 'Mandalay Store',
    ),
  ];

  static const customers = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(
      value: 'customer_1',
      label: 'Khin Maung',
    ),
    PaymentAppDropdownItem(
      value: 'customer_2',
      label: 'Su Myat',
    ),
  ];

  static const paymentMethods = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(value: 'kpay', label: 'KPay'),
    PaymentAppDropdownItem(value: 'wave_money', label: 'Wave Money'),
    PaymentAppDropdownItem(value: 'aya_banking', label: 'AYA Banking'),
    PaymentAppDropdownItem(value: 'mpu_card', label: 'MPU Card'),
    PaymentAppDropdownItem(value: 'cash_on_delivery', label: 'Cash on Delivery'),
  ];

  static const paymentStatuses = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(value: 'pending', label: 'Pending'),
    PaymentAppDropdownItem(value: 'processing', label: 'Processing'),
    PaymentAppDropdownItem(value: 'successful', label: 'Successful'),
    PaymentAppDropdownItem(value: 'failed', label: 'Failed'),
    PaymentAppDropdownItem(value: 'cancelled', label: 'Cancelled'),
    PaymentAppDropdownItem(value: 'refunded', label: 'Refunded'),
  ];

  static const settlementStatuses = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(value: 'pending', label: 'Pending'),
    PaymentAppDropdownItem(value: 'scheduled', label: 'Scheduled'),
    PaymentAppDropdownItem(value: 'processing', label: 'Processing'),
    PaymentAppDropdownItem(value: 'completed', label: 'Completed'),
    PaymentAppDropdownItem(value: 'failed', label: 'Failed'),
  ];

  static const payoutStatuses = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(value: 'pending', label: 'Pending'),
    PaymentAppDropdownItem(value: 'processing', label: 'Processing'),
    PaymentAppDropdownItem(value: 'paid', label: 'Paid'),
    PaymentAppDropdownItem(value: 'failed', label: 'Failed'),
  ];

  static const currencies = <PaymentAppDropdownItem<String>>[
    PaymentAppDropdownItem(value: 'MMK', label: 'MMK'),
    PaymentAppDropdownItem(value: 'USD', label: 'USD'),
  ];
}