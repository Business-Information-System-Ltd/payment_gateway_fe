
import 'package:flutter/material.dart';

import '../shared/layout/bs_page.dart';

class SampleHomePage extends StatelessWidget {
  const SampleHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BsPage(
      title: '',
      body: const CustomerDashboardContent(),
    );
  }
}

// ======================================================
// CUSTOMER DASHBOARD CONTENT
// ======================================================

class CustomerDashboardContent extends StatelessWidget {
  const CustomerDashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Dashboard Overview',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),

          const SizedBox(height: 24),

          // SUMMARY CARDS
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

          const Expanded(
            child: RecentOrdersSection(),
          ),
        ],
      ),
    );
  }
}

// ======================================================
// DASHBOARD SUMMARY CARD
// ======================================================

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      height: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant,
        ),
        boxShadow: [
          BoxShadow(
            color: theme.brightness == Brightness.dark
                ? Colors.black26
                : Colors.black12,
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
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
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),

                const SizedBox(height: 7),

                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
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

// ======================================================
// RECENT ORDERS SECTION
// ======================================================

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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colors.outlineVariant,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Recent Orders',
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            Divider(
              height: 1,
              color: colors.outlineVariant,
            ),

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
                                  WidgetStatePropertyAll(
                                colors.surfaceContainerHighest,
                              ),

                              dataRowColor:
                                  WidgetStatePropertyAll(
                                colors.surface,
                              ),

                              headingTextStyle:
                                  theme.textTheme.labelLarge?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.bold,
                              ),

                              dataTextStyle:
                                  theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurface,
                              ),

                              columns: const [
                                DataColumn(
                                  label: Text('Order ID'),
                                ),
                                DataColumn(
                                  label: Text('Product'),
                                ),
                                DataColumn(
                                  label: Text('Date'),
                                ),
                                DataColumn(
                                  label: Text('Amount'),
                                ),
                                DataColumn(
                                  label: Text('Status'),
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

// ======================================================
// ORDER MODEL
// ======================================================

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

// ======================================================
// ORDER STATUS BADGE
// ======================================================

class OrderStatusBadge extends StatelessWidget {
  final String status;

  const OrderStatusBadge({
    super.key,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    late final Color color;

    switch (status) {
      case 'Completed':
        color = Colors.green;
        break;

      case 'Pending':
        color = Colors.orange;
        break;

      case 'Processing':
        color = colors.primary;
        break;

      default:
        color = colors.onSurfaceVariant;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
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
