/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : payment_table_row.dart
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

class PaymentTableRow {
  PaymentTableRow._();

  static DataRow build({
    required String orderId,
    required String customer,
    required String date,
    required String paymentMethod,
    required String orderAmount,
    required String paymentStatus,
    required String settlementStatus,
  }) {
    return DataRow(
      cells: [
        DataCell(Text(orderId)),
        DataCell(Text(customer)),
        DataCell(Text(date)),
        DataCell(Text(paymentMethod)),
        DataCell(Text(orderAmount)),
        DataCell(PaymentStatusBadge(status: paymentStatus)),
        DataCell(PaymentStatusBadge(status: settlementStatus)),
      ],
    );
  }
}