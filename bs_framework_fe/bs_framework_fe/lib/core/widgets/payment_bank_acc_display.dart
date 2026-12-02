/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : bank_account_display.dart
Purpose      : Displays bank account details with a masked account number.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/material.dart';

class PaymentBankAccountDisplay extends StatelessWidget {
  const PaymentBankAccountDisplay({
    super.key,
    required this.bankName,
    required this.accountNumber,
    required this.merchantName,
    required this.currency,
  });

  final String bankName;
  final String accountNumber;
  final String merchantName;
  final String currency;

  String get _maskedAccountNumber {
    if (accountNumber.isEmpty) return 'Not provided';

    final lastFour = accountNumber.length <= 4
        ? accountNumber
        : accountNumber.substring(accountNumber.length - 4);

    return '•••• $lastFour';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.account_balance),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    bankName,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _DetailRow(
              label: 'Account number',
              value: _maskedAccountNumber,
            ),
            _DetailRow(
              label: 'Merchant',
              value: merchantName,
            ),
            _DetailRow(
              label: 'Currency',
              value: currency,
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}