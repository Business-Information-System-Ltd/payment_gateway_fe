import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class CustomerOrderPage extends ConsumerStatefulWidget {
  const CustomerOrderPage({
    super.key,
    required this.apiService,
  });

  final MerchantApiService apiService;

  @override
  ConsumerState<CustomerOrderPage> createState() => _CustomerOrderPageState();
}

class _CustomerOrderPageState extends ConsumerState<CustomerOrderPage> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _orders = [];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  Future<void> _loadOrders() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = ref.read(merchantTokenProvider);
      if (token == null || token.isEmpty) {
        throw Exception('Merchant session not found. Please sign in again.');
      }

      final orders = await widget.apiService.fetchCustomerOrders(token: token);

      if (!mounted) return;
      setState(() {
        _orders = orders;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.toString().replaceFirst('Exception: ', '');
        _isLoading = false;
      });
    }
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
                'Customer Orders',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'View and manage orders placed by your customers.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              Card(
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
                      Text(
                        'Orders',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(36),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_error != null)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Text(
                                  _error!,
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrdersTable(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 1100,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 18,
              ),
              color: colors.surfaceContainerHighest,
              child: Row(
                children: [
                  _OrderColumn(title: 'Order', flex: 10),
                  _OrderColumn(title: 'Customer', flex: 16),
                  _OrderColumn(title: 'Date', flex: 14),
                  _OrderColumn(title: 'Items', flex: 25),
                  _OrderColumn(title: 'Amount', flex: 15),
                  _OrderColumn(title: 'Order status', flex: 20),
                ],
              ),
            ),
            for (final order in _orders) _buildOrderRow(order, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderRow(Map<String, dynamic> order, ThemeData theme) {
    final colors = theme.colorScheme;
    final customer = order['customer_name']?.toString() ??
        order['customer']?.toString() ??
        '—';
    final items = _formatItems(order['items']);
    final date = _formatDate(order['created_at']?.toString());
    final amount = order['total_amount']?.toString() ?? '—';
    final currency = order['currency']?.toString() ?? '';
    final status = order['order_status']?.toString() ?? '—';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: colors.outlineVariant)),
      ),
      child: Row(
        children: [
          _OrderCell(value: '#${order['id'] ?? '—'}', flex: 10),
          _OrderCell(value: customer, flex: 16),
          _OrderCell(value: date, flex: 14),
          _OrderCell(value: items, flex: 25),
          _OrderCell(value: '$amount $currency'.trim(), flex: 15),
          Expanded(
            flex: 20,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Chip(
                label: Text(status),
                visualDensity: VisualDensity.compact,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatItems(dynamic rawItems) {
    if (rawItems is! List || rawItems.isEmpty) return '—';

    return rawItems.map((item) {
      if (item is! Map) return '';
      final name = item['item_name']?.toString() ?? 'Item';
      final quantity = item['quantity']?.toString() ?? '1';
      return '$name × $quantity';
    }).where((item) => item.isNotEmpty).join(', ');
  }

  String _formatDate(String? value) {
    if (value == null) return '—';
    final date = DateTime.tryParse(value);
    if (date == null) return value;

    return '${date.year}-${date.month.toString().padLeft(2, '0')}-'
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
    return Expanded(
      flex: flex,
      child: Text(
        title,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.onSurface,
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