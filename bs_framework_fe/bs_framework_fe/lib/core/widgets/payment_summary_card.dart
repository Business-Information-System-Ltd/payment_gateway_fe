/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : summary_card.dart
Purpose      : Provides reusable summary cards for the payment gateway dashboard.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/material.dart';

class PaymentSummaryCard extends StatelessWidget {
  const PaymentSummaryCard({
    super.key,
    required this.title,
    required this.value,
    this.icon,
  });

  final String title;
  final String value;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            if (icon != null) Icon(icon),
          ],
        ),
      ),
    );
  }
}

/// Ready-to-use dashboard summary card configurations.
class PaymentSummaryCards {
  PaymentSummaryCards._();

  static PaymentSummaryCard awaitingSettlement({
    required String value,
  }) {
    return PaymentSummaryCard(
      title: 'Awaiting settlement',
      value: value,
      icon: Icons.schedule,
    );
  }

  static PaymentSummaryCard availableForPayout({
    required String value,
  }) {
    return PaymentSummaryCard(
      title: 'Available for payout',
      value: value,
      icon: Icons.account_balance_wallet_outlined,
    );
  }

  static PaymentSummaryCard feesThisWeek({
    required String value,
  }) {
    return PaymentSummaryCard(
      title: 'Fees this week',
      value: value,
      icon: Icons.trending_down,
    );
  }

  static PaymentSummaryCard nextPayoutDate({
  required String value,
}) {
  return PaymentSummaryCard(
    title: 'Next payout date',
    value: value,
    icon: Icons.calendar_today,
  );
}
}