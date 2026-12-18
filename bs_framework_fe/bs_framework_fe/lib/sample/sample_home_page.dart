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

import '../shared/layout/bs_page.dart';
import '../shared/layout/bs_toolbar.dart';

class SampleHomePage extends StatelessWidget {
  const SampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BsPage(
      title: '',
      toolbar: BsToolbar(
        children: const [],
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
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [

          // ==================================
          // FIXED DASHBOARD TITLE
          // ==================================

          const Text(
            'Dashboard Overview',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF172B4D),
            ),
          ),

          const SizedBox(height: 24),

          // ==================================
          // FIXED SUMMARY CARDS
          // ==================================

          LayoutBuilder(
            builder: (context, constraints) {
              const double cardWidth = 230;
              const double spacing = 16;

              const double minRowWidth =
                  (cardWidth * 4) + (spacing * 3);

              final double rowWidth =
                  constraints.maxWidth > minRowWidth
                      ? constraints.maxWidth
                      : minRowWidth;

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: rowWidth,
                  height: 105,
                  child: Row(
                    children: const [

                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Total Orders',
                          value: '12',
                          icon: Icons.shopping_bag_outlined,
                          color: Color(0xFF0D6EFD),
                        ),
                      ),

                      SizedBox(width: spacing),

                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Total Spent',
                          value: 'MMK 450,000',
                          icon: Icons.account_balance_wallet_outlined,
                          color: Color(0xFF16A36A),
                        ),
                      ),

                      SizedBox(width: spacing),

                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Cart Items',
                          value: '5',
                          icon: Icons.shopping_cart_outlined,
                          color: Color(0xFFFF9800),
                        ),
                      ),

                      SizedBox(width: spacing),

                      Expanded(
                        child: DashboardSummaryCard(
                          title: 'Products',
                          value: '24',
                          icon: Icons.inventory_2_outlined,
                          color: Color(0xFF8B5CF6),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 24),

          // ==================================
          // RECENT ORDERS SCROLLABLE AREA
          // ==================================

          const Expanded(
            child: RecentOrdersSection(),
          ),
        ],
      ),
    );
  }
}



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
      width: double.infinity,
      height: double.infinity,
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
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
// RECENT ORDERS SECTION
// ==========================================

class RecentOrdersSection extends StatefulWidget {
  const RecentOrdersSection({super.key});

  @override
  State<RecentOrdersSection> createState() =>
      _RecentOrdersSectionState();
}

class _RecentOrdersSectionState
    extends State<RecentOrdersSection> {

  final ScrollController _horizontalController =
      ScrollController();

  final ScrollController _verticalController =
      ScrollController();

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
    DashboardOrder(
      orderId: 'ORD-004',
      productName: 'Bluetooth Speaker',
      date: '15/12/2026',
      amount: 'MMK 95,000',
      status: 'Completed',
    ),
    DashboardOrder(
      orderId: 'ORD-005',
      productName: 'Leather Backpack',
      date: '16/12/2026',
      amount: 'MMK 75,000',
      status: 'Pending',
    ),
    DashboardOrder(
      orderId: 'ORD-006',
      productName: 'Gaming Mouse',
      date: '17/12/2026',
      amount: 'MMK 45,000',
      status: 'Completed',
    ),
    DashboardOrder(
      orderId: 'ORD-007',
      productName: 'Mechanical Keyboard',
      date: '18/12/2026',
      amount: 'MMK 95,000',
      status: 'Processing',
    ),
    DashboardOrder(
      orderId: 'ORD-008',
      productName: 'Laptop Stand',
      date: '19/12/2026',
      amount: 'MMK 35,000',
      status: 'Pending',
    ),
    DashboardOrder(
      orderId: 'ORD-009',
      productName: 'USB Hub',
      date: '20/12/2026',
      amount: 'MMK 25,000',
      status: 'Completed',
    ),
    DashboardOrder(
      orderId: 'ORD-010',
      productName: 'Webcam',
      date: '21/12/2026',
      amount: 'MMK 65,000',
      status: 'Processing',
    ),
  ];

  @override
  void dispose() {
    _horizontalController.dispose();
    _verticalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            // RECENT ORDERS TITLE
            const Text(
              'Recent Orders',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF172B4D),
              ),
            ),

            const SizedBox(height: 16),

            const Divider(
              height: 1,
              color: Color(0xFFE9EDF3),
            ),

            // ==================================
            // VERTICAL + HORIZONTAL SCROLLBAR
            // ==================================

            Expanded(
              child: Scrollbar(
                controller: _verticalController,
                thumbVisibility: true,
                trackVisibility: true,
                interactive: true,
                scrollbarOrientation:
                    ScrollbarOrientation.right,

                child: SingleChildScrollView(
                  controller: _verticalController,
                  scrollDirection: Axis.vertical,

                  child: LayoutBuilder(
                    builder: (context, constraints) {

                      return Scrollbar(
                        controller: _horizontalController,
                        thumbVisibility: true,
                        trackVisibility: true,
                        interactive: true,
                        scrollbarOrientation:
                            ScrollbarOrientation.bottom,

                        child: SingleChildScrollView(
                          controller: _horizontalController,
                          scrollDirection: Axis.horizontal,

                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minWidth: constraints.maxWidth,
                            ),

                            child: DataTable(
                              columnSpacing: 35,
                              horizontalMargin: 16,
                              headingRowHeight: 55,
                              dataRowMinHeight: 58,
                              dataRowMaxHeight: 65,

                              headingRowColor:
                                  WidgetStateProperty.all(
                                const Color(0xFFF4F7FB),
                              ),

                              columns: const [
                                DataColumn(
                                  label: Text(
                                    'Order ID',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),

                                DataColumn(
                                  label: Text(
                                    'Product',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),

                                DataColumn(
                                  label: Text(
                                    'Date',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),

                                DataColumn(
                                  label: Text(
                                    'Amount',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),

                                DataColumn(
                                  label: Text(
                                    'Status',
                                    style: TextStyle(
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],

                              rows: orders.map((order) {
                                return DataRow(
                                  cells: [
                                    DataCell(
                                      Text(order.orderId),
                                    ),

                                    DataCell(
                                      Text(order.productName),
                                    ),

                                    DataCell(
                                      Text(order.date),
                                    ),

                                    DataCell(
                                      Text(
                                        order.amount,
                                        style: const TextStyle(
                                          fontWeight:
                                              FontWeight.w600,
                                        ),
                                      ),
                                    ),

                                    DataCell(
                                      OrderStatusBadge(
                                        status: order.status,
                                      ),
                                    ),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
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
