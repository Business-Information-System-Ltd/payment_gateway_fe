import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class MerchantDashboardPage extends ConsumerStatefulWidget {
  const MerchantDashboardPage({
    super.key,
    required this.apiService,
  });

  final MerchantApiService apiService;

  @override
  ConsumerState<MerchantDashboardPage> createState() =>
      _MerchantDashboardPageState();
}

class _MerchantDashboardPageState
    extends ConsumerState<MerchantDashboardPage> {
  bool _isLoadingOrders = true;
  String? _ordersError;
  List<Map<String, dynamic>> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    if (mounted) {
      setState(() {
        _isLoadingOrders = true;
        _ordersError = null;
      });
    }

    try {
      final token = ref.read(merchantTokenProvider);

      if (token == null || token.isEmpty) {
        throw Exception('Merchant token is missing. Please sign in again.');
      }

      final orders = await widget.apiService.fetchCustomerOrders(
        token: token,
      );

      if (!mounted) return;

      setState(() {
        _orders = orders;
        _isLoadingOrders = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _ordersError = error.toString().replaceFirst('Exception: ', '');
        _isLoadingOrders = false;
      });
    }
  }

  List<Map<String, dynamic>> get _paidOrders {
    return _orders.where((order) {
      return order['order_status']?.toString().toLowerCase() == 'paid';
    }).toList();
  }

  double _amount(Map<String, dynamic> order) {
    return double.tryParse(order['total_amount']?.toString() ?? '') ?? 0;
  }

  double get _totalRevenue {
    return _paidOrders.fold<double>(
      0,
      (total, order) => total + _amount(order),
    );
  }

  double get _averageOrderValue {
    if (_paidOrders.isEmpty) return 0;
    return _totalRevenue / _paidOrders.length;
  }

  int get _newCustomers {
    final firstOrderByCustomer = <String, DateTime>{};

    for (final order in _orders) {
      final rawCustomer = order['customer'];
      final customerId = rawCustomer is Map
          ? rawCustomer['id']?.toString()
          : rawCustomer?.toString();

      final orderDate = DateTime.tryParse(
        order['created_at']?.toString() ?? '',
      )?.toLocal();

      if (customerId == null || orderDate == null) continue;

      final firstOrder = firstOrderByCustomer[customerId];
      if (firstOrder == null || orderDate.isBefore(firstOrder)) {
        firstOrderByCustomer[customerId] = orderDate;
      }
    }

    final thirtyDaysAgo = DateTime.now().subtract(
      const Duration(days: 30),
    );

    return firstOrderByCustomer.values
        .where((date) => !date.isBefore(thirtyDaysAgo))
        .length;
  }

  String get _currency {
    if (_orders.isEmpty) return 'MMK';
    return _orders.first['currency']?.toString() ?? 'MMK';
  }

  String _money(double amount) {
    return '$_currency ${amount.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Merchant Dashboard',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Welcome back. Here is your business overview.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),

              LayoutBuilder(
                builder: (context, constraints) {
                  final columns = constraints.maxWidth >= 900
                      ? 4
                      : constraints.maxWidth >= 600
                          ? 2
                          : 1;
                  const spacing = 14.0;
                  final cardWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;

                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      SizedBox(
                        width: cardWidth,
                        child: _SummaryCard(
                          title: 'Total revenue',
                          value: _money(_totalRevenue),
                          subtitle: 'Paid orders',
                          icon: Icons.payments_outlined,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _SummaryCard(
                          title: 'Orders',
                          value: '${_orders.length}',
                          subtitle: 'All statuses',
                          icon: Icons.receipt_long_outlined,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _SummaryCard(
                          title: 'New customers',
                          value: '$_newCustomers',
                          subtitle: 'First order in last 30 days',
                          icon: Icons.people_outline,
                        ),
                      ),
                      SizedBox(
                        width: cardWidth,
                        child: _SummaryCard(
                          title: 'Average order value',
                          value: _money(_averageOrderValue),
                          subtitle: 'Paid orders',
                          icon: Icons.show_chart,
                        ),
                      ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 24),
              _buildRecentOrders(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentOrders(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Recent orders',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh orders',
                  onPressed: _isLoadingOrders ? null : _loadOrders,
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (_isLoadingOrders)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_ordersError != null)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        _ordersError!,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colors.error),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _loadOrders,
                        icon: const Icon(Icons.refresh),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_orders.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 36),
                  child: Text(
                    'No order information to display',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              _buildOrdersTable(context),
          ],
        ),
      ),
    );
  }

  Widget _buildOrdersTable(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final recentOrders = _orders.take(5).toList();

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 930,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 15,
              ),
              color: colors.surfaceContainerHighest,
              child: Row(
                children: [
                  _OrderColumn(title: 'Date', flex: 12),
                  _OrderColumn(title: 'Order', flex: 8),
                  _OrderColumn(title: 'Customer', flex: 18),
                  _OrderColumn(title: 'Amount', flex: 14),
                  _OrderColumn(title: 'Status', flex: 8),
                  _OrderColumn(title: 'Items', flex: 20),
                ],
              ),
            ),
            for (final entry in recentOrders.asMap().entries)
  _buildOrderRow(entry.value, theme, entry.key + 1),
          ],
        ),
      ),
    );
  }

 Widget _buildOrderRow(
  Map<String, dynamic> order,
  ThemeData theme,
  int rowNumber,
){
    final rawCustomer = order['customer'];
    final customer = order['customer_name']?.toString() ??
        (rawCustomer is Map
            ? rawCustomer['id']?.toString() ?? '—'
            : rawCustomer?.toString() ?? '—');

    final date = _formatDate(order['created_at']?.toString());
    final amount = order['total_amount']?.toString() ?? '—';
    final currency = order['currency']?.toString() ?? '';
    final status = order['order_status']?.toString() ?? '—';

    final rawItems = order['items'];
    final items = rawItems is List
        ? rawItems.map((item) {
            if (item is! Map) return '';
            final name = item['item_name']?.toString() ?? 'Item';
            final quantity = item['quantity']?.toString() ?? '1';
            return '$name × $quantity';
          }).where((item) => item.isNotEmpty).join(', ')
        : '—';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          _OrderCell(value: date, flex: 12),
          _OrderCell(value: '#$rowNumber', flex: 8),
           _OrderCell(value: customer, flex: 18),
          _OrderCell(value: '$amount $currency'.trim(), flex: 14),
          _OrderStatusCell(status: status, flex: 8),
          _OrderCell(value: items.isEmpty ? '—' : items, flex: 20),
        ],
      ),
    );
  }

  String _formatDate(String? value) {
    if (value == null) return '—';

    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value;

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}

class _OrderColumn extends StatelessWidget {
  const _OrderColumn({
    required this.title,
    required this.flex,
  });

  final String title;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      flex: flex,
      child: Text(
        title,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.onSurface,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _OrderCell extends StatelessWidget {
  const _OrderCell({
    required this.value,
    required this.flex,
  });

  final String value;
  final int flex;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.only(right: 8),
        child: Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ),
    );
  }
}
class _OrderStatusCell extends StatelessWidget {
  const _OrderStatusCell({
    required this.status,
    required this.flex,
  });

  final String status;
  final int flex;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    final Color backgroundColor;
    final Color foregroundColor;

    switch (status.toLowerCase()) {
      case 'pending':
        backgroundColor = Colors.amber.withValues(alpha: 0.18);
        foregroundColor = Colors.amber.shade800;
        break;
      case 'approved':
        backgroundColor = Colors.green.withValues(alpha: 0.16);
        foregroundColor = Colors.green.shade700;
        break;
      case 'failed':
        backgroundColor = colors.errorContainer;
        foregroundColor = colors.onErrorContainer;
        break;
      default:
        backgroundColor = colors.surfaceContainerHighest;
        foregroundColor = colors.onSurfaceVariant;
    }

    return Expanded(
      flex: flex,
      child: Align(
        alignment: Alignment.centerLeft,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            status,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: foregroundColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}


class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                Icon(
                  icon,
                  color: colors.onSurfaceVariant,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(
                color: colors.onSurface,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  
}