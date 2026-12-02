/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : payment_payout_history_row.dart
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
import 'payment_status_badge.dart';

class PayoutHistoryRow {
  PayoutHistoryRow._();

  static DataRow build({
    required String merchant,
    required String payoutPeriod,
    required String grossEligibleAmount,
    required String providerFee,
    required String platformFee,
    required String netPayout,
    required String destinationAccount,
    required String payoutStatus,
    required String bankReference,
  }) {
    return DataRow(
      cells: [
        DataCell(Text(merchant)),
        DataCell(Text(payoutPeriod)),
        DataCell(Text(grossEligibleAmount)),
        DataCell(Text(providerFee)),
        DataCell(Text(platformFee)),
        DataCell(Text(netPayout)),
        DataCell(Text(destinationAccount)),
        DataCell(PaymentStatusBadge(status: payoutStatus)),
        DataCell(Text(bankReference)),
      ],
    );
  }
}