/*
===============================================================================
BizSoft Frontend Framework
===============================================================================

File Name    : status_badge.dart
Purpose      : Provides a reusable status badge for payment gateway screens.
Company      : BizSoft Systems
Created By   : BizSoft Frontend Framework Team

===============================================================================
*/

import 'package:flutter/material.dart';

class PaymentStatusBadge extends StatelessWidget {
  const PaymentStatusBadge({
    super.key,
    required this.status,
  });

  final String status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final color = _statusColor(status, colorScheme);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Text(
        status,
        style: theme.textTheme.labelMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _statusColor(String status, ColorScheme colors) {
    switch (status.toLowerCase()) {
      case 'paid':
      case 'successful':
      case 'available':
      case 'available for payout':
        return Colors.green.shade700;

      case 'failed':
      case 'refunded':
      case 'reversed':
        return colors.error;

      case 'processing':
        return Colors.blue.shade700;

      case 'under review':
      case 'awaiting settlement':
      case 'pending':
        return Colors.orange.shade800;

      default:
        return colors.onSurfaceVariant;
    }
  }
}

/// Deduplicated statuses used by the payment gateway.
class PaymentStatuses {
  PaymentStatuses._();

  static const paid = 'Paid';
  static const pending = 'Pending';
  static const processing = 'Processing';
  static const failed = 'Failed';
  static const refunded = 'Refunded';
  static const awaitingSettlement = 'Awaiting settlement';
  static const available = 'Available';
  static const successful = 'Successful';
  static const underReview = 'Under review';
  static const availableForPayout = 'Available for payout';
  static const reversed = 'Reversed';

  static const all = <String>[
    paid,
    pending,
    processing,
    failed,
    refunded,
    awaitingSettlement,
    available,
    successful,
    underReview,
    availableForPayout,
    reversed,
  ];
}