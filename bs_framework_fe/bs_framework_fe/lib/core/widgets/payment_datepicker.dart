/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : payment_datepicker.dart
Purpose      : Provides reusable date picker fields for the payment gateway.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

Notes        :
- Uses Theme.of(context) to support theme changes.
- Uses Flutter's built-in date picker.

===============================================================================
*/

import 'package:flutter/material.dart';

class PaymentDatePicker extends StatelessWidget {
  const PaymentDatePicker({
    super.key,
    required this.label,
    required this.onDateSelected,
    this.selectedDate,
    this.firstDate,
    this.lastDate,
    this.enabled = true,
    this.errorText,
  });

  final String label;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateSelected;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool enabled;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final displayedDate = selectedDate == null
        ? ''
        : '${selectedDate!.day.toString().padLeft(2, '0')}/'
            '${selectedDate!.month.toString().padLeft(2, '0')}/'
            '${selectedDate!.year}';

    return InkWell(
      onTap: enabled
          ? () async {
              final today = DateUtils.dateOnly(DateTime.now());
              final pickedDate = await showDatePicker(
                context: context,
                initialDate: selectedDate ?? today,
                firstDate: firstDate ?? DateTime(2000),
                lastDate: lastDate ?? DateTime(2100),
              );

              if (pickedDate != null) {
                onDateSelected(pickedDate);
              }
            }
          : null,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          enabled: enabled,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(
          displayedDate.isEmpty ? 'Select date' : displayedDate,
          style: displayedDate.isEmpty
              ? theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                )
              : theme.textTheme.bodyLarge,
        ),
      ),
    );
  }
}

/// Preset date picker fields for payment gateway screens.
class PaymentDatePickers {
  PaymentDatePickers._();

  static PaymentDatePicker singleDate({
    required DateTime? selectedDate,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    return PaymentDatePicker(
      label: 'Single date',
      selectedDate: selectedDate,
      onDateSelected: onDateSelected,
    );
  }

  static PaymentDatePicker startDate({
    required DateTime? selectedDate,
    required ValueChanged<DateTime> onDateSelected,
    DateTime? endDate,
  }) {
    return PaymentDatePicker(
      label: 'Start date',
      selectedDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: endDate ?? DateTime(2100),
      onDateSelected: onDateSelected,
    );
  }

  static PaymentDatePicker endDate({
    required DateTime? selectedDate,
    required ValueChanged<DateTime> onDateSelected,
    DateTime? startDate,
  }) {
    return PaymentDatePicker(
      label: 'End date',
      selectedDate: selectedDate,
      firstDate: startDate ?? DateTime(2000),
      lastDate: DateTime(2100),
      onDateSelected: onDateSelected,
    );
  }

  static PaymentDatePicker payoutPeriod({
    required DateTime? selectedDate,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    return PaymentDatePicker(
      label: 'Payout period',
      selectedDate: selectedDate,
      onDateSelected: onDateSelected,
    );
  }

  static PaymentDatePicker dashboardDateRange({
    required DateTime? selectedDate,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    return PaymentDatePicker(
      label: 'Dashboard date range',
      selectedDate: selectedDate,
      onDateSelected: onDateSelected,
    );
  }

  static PaymentDatePicker transactionDate({
    required DateTime? selectedDate,
    required ValueChanged<DateTime> onDateSelected,
  }) {
    return PaymentDatePicker(
      label: 'Transaction date',
      selectedDate: selectedDate,
      onDateSelected: onDateSelected,
    );
  }
}