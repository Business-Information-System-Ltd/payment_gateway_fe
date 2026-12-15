/*
===============================================================================
 BizSoft Frontend Framework
===============================================================================

 File Name    : sample_home_page.dart
 Purpose      : sample home page.
 Company      : BizSoft Systems
 Created By   : BizSoft Frontend Framework Team

 Notes        :
 - This is a common framework widget or source file.
 - Do not add FAR, HR, Partner, or module-specific business logic here unless this file is inside a module folder.
 - Use Theme.of(context) to support future theme changes where UI styling is needed.
 - Business screens should use BizSoft reusable widgets instead of raw Flutter widgets.

===============================================================================
*/

// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// import '../shared/buttons/bs_action_button.dart';
// import '../shared/layout/bs_page.dart';
// import '../shared/layout/bs_section_card.dart';
// import '../shared/layout/bs_toolbar.dart';

// class SampleHomePage extends StatelessWidget {
//   const SampleHomePage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return BsPage(
//       title: 'BizSoft Frontend Framework',
//       toolbar: BsToolbar(
//         children: [
//           BsActionButton(
//             label: 'Master List',
//             icon: Icons.table_rows,
//             onPressed: () => context.go('/sample/master-list'),
//           ),
//           BsActionButton(
//             label: 'Master Form',
//             icon: Icons.edit_note,
//             onPressed: () => context.go('/sample/master-form'),
//           ),
//           BsActionButton(
//             label: 'Lookup',
//             icon: Icons.search,
//             onPressed: () => context.go('/sample/lookup'),
//           ),
//           BsActionButton(
//             label: 'Report',
//             icon: Icons.assessment,
//             onPressed: () => context.go('/sample/report'),
//           ),
//           BsActionButton(
//             label: 'Material Widgets',
//             icon: Icons.widgets,
//             onPressed: () => context.go('/sample/material-widgets'),
//           ),
//           BsActionButton(
//             label: 'Branches',
//             icon: Icons.account_tree,
//             onPressed: () => context.go('/common/branches'),
//           ),
//         ],
//       ),
//       body: const BsSectionCard(
//         title: 'Welcome',
//         child: Text(
//           'Use the menu and sample pages to learn how to build BizSoft screens with reusable Bs widgets.',
//         ),
//       ),
//     );
//   }
// }


import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../shared/buttons/bs_action_button.dart';
import '../shared/layout/bs_page.dart';
import '../shared/layout/bs_section_card.dart';
import '../shared/layout/bs_toolbar.dart';

class SampleHomePage extends StatelessWidget {
  const SampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BsPage(
      title: '',

      toolbar: BsToolbar(
        children: [
          // BsActionButton(
          //   label: 'Master List',
          //   icon: Icons.table_rows,
          //   onPressed: () => context.go('/sample/master-list'),
          // ),
          // BsActionButton(
          //   label: 'Master Form',
          //   icon: Icons.edit_note,
          //   onPressed: () => context.go('/sample/master-form'),
          // ),
          // BsActionButton(
          //   label: 'Lookup',
          //   icon: Icons.search,
          //   onPressed: () => context.go('/sample/lookup'),
          // ),
          // BsActionButton(
          //   label: 'Report',
          //   icon: Icons.assessment,
          //   onPressed: () => context.go('/sample/report'),
          // ),
          // BsActionButton(
          //   label: 'Material Widgets',
          //   icon: Icons.widgets,
          //   onPressed: () => context.go('/sample/material-widgets'),
          // ),
          // BsActionButton(
          //   label: 'Branches',
          //   icon: Icons.account_tree,
          //   onPressed: () => context.go('/common/branches'),
          // ),
        ],
      ),

      body: const CustomerDashboardContent(),
    );
  }
}

// ==========================================
// CUSTOMER DASHBOARD CONTENT
// ==========================================

class CustomerDashboardContent extends StatelessWidget {
  const CustomerDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // WELCOME SECTION
          const BsSectionCard(
            title: 'Welcome Back!',
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: Color(0xFFE8F0FF),
                    child: Icon(
                      Icons.person_outline,
                      size: 30,
                      color: Color(0xFF0D6EFD),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, Customer!',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF172B4D),
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Discover products and manage your purchases.',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // SUMMARY SECTION
          const Text(
            'Dashboard Overview',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),

          const SizedBox(height: 15),

          LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth >= 1000
                  ? 4
                  : constraints.maxWidth >= 550
                      ? 2
                      : 1;

              return GridView.count(
                crossAxisCount: columns,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: columns == 1 ? 3.5 : 2.0,
                children: const [
                  DashboardSummaryCard(
                    title: 'Total Orders',
                    value: '12',
                    icon: Icons.shopping_bag_outlined,
                    color: Color(0xFF0D6EFD),
                  ),
                  DashboardSummaryCard(
                    title: 'Total Spent',
                    value: 'MMK 450,000',
                    icon: Icons.account_balance_wallet_outlined,
                    color: Color(0xFF16A36A),
                  ),
                  DashboardSummaryCard(
                    title: 'Cart Items',
                    value: '5',
                    icon: Icons.shopping_cart_outlined,
                    color: Color(0xFFFF9800),
                  ),
                  DashboardSummaryCard(
                    title: 'Products',
                    value: '24',
                    icon: Icons.inventory_2_outlined,
                    color: Color(0xFF8B5CF6),
                  ),
                ],
              );
            },
          ),

          const SizedBox(height: 25),

          // RECENT ORDERS
          const BsSectionCard(
            title: 'Recent Orders',
            child: RecentOrdersTable(),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// DASHBOARD SUMMARY CARD
// ==========================================

class DashboardSummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const DashboardSummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE9EDF3),
        ),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 27,
            ),
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 7),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172B4D),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================
// RECENT ORDERS TABLE
// ==========================================

class RecentOrdersTable extends StatelessWidget {
  const RecentOrdersTable({super.key});

  static const List<DashboardOrder> orders = [
    DashboardOrder(
      orderId: 'ORD-001',
      productName: 'Wireless Headphones',
      date: '12/12/2026',
      amount: 'MMK 85,000',
      status: 'Completed',
    ),
    DashboardOrder(
      orderId: 'ORD-002',
      productName: 'Smart Watch',
      date: '13/12/2026',
      amount: 'MMK 120,000',
      status: 'Pending',
    ),
    DashboardOrder(
      orderId: 'ORD-003',
      productName: 'Running Shoes',
      date: '14/12/2026',
      amount: 'MMK 65,000',
      status: 'Processing',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        headingRowColor: WidgetStateProperty.all(
          const Color(0xFFF4F7FB),
        ),
        columns: const [
          DataColumn(label: Text('Order ID')),
          DataColumn(label: Text('Product')),
          DataColumn(label: Text('Date')),
          DataColumn(label: Text('Amount')),
          DataColumn(label: Text('Status')),
        ],
        rows: orders.map((order) {
          return DataRow(
            cells: [
              DataCell(
                Text(
                  order.orderId,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              DataCell(Text(order.productName)),
              DataCell(Text(order.date)),
              DataCell(Text(order.amount)),
              DataCell(
                OrderStatusBadge(status: order.status),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

// ==========================================
// ORDER MODEL
// ==========================================

class DashboardOrder {
  final String orderId;
  final String productName;
  final String date;
  final String amount;
  final String status;

  const DashboardOrder({
    required this.orderId,
    required this.productName,
    required this.date,
    required this.amount,
    required this.status,
  });
}

// ==========================================
// ORDER STATUS BADGE
// ==========================================

class OrderStatusBadge extends StatelessWidget {
  final String status;

  const OrderStatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final Color color;

    switch (status) {
      case 'Completed':
        color = Colors.green;
        break;
      case 'Pending':
        color = Colors.orange;
        break;
      default:
        color = Colors.blue;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
