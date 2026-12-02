/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : payment_payout_table_row.dart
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

class PayoutTableRow {
  PayoutTableRow._();

  static DataRow build({
    required String payoutPeriod,
    required String netAmount,
    required String bankAccount,
    required String payoutStatus,
    required String bankReference,
  }) {
    return DataRow(
      cells: [
        DataCell(Text(payoutPeriod)),
        DataCell(Text(netAmount)),
        DataCell(Text(bankAccount)),
        DataCell(PaymentStatusBadge(status: payoutStatus)),
        DataCell(Text(bankReference)),
      ],
    );
  }
}

