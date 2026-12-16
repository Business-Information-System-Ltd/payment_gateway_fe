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
  static const double _minimumTableWidth = 850;

  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _orders = [];

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedStatus = 'All';
  String _dateFilter = 'All dates';
  DateTime? _startDate;
  DateTime? _endDate;

  final List<_OrderColumnDefinition> _columns = [
    const _OrderColumnDefinition(keyName: 'date', title: 'Date', flex: 13),
    const _OrderColumnDefinition(
      keyName: 'customer',
      title: 'Customer',
      flex: 15,
    ),
    const _OrderColumnDefinition(keyName: 'id', title: 'Order', flex: 9),
    const _OrderColumnDefinition(keyName: 'items', title: 'Items', flex: 23),
    const _OrderColumnDefinition(keyName: 'amount', title: 'Amount', flex: 14),
    const _OrderColumnDefinition(
      keyName: 'status',
      title: 'Order status',
      flex: 15,
    ),
    const _OrderColumnDefinition(keyName: 'action', title: 'Action', flex: 11),
  ];

  @override
  void initState() {
    super.initState();
    _loadOrders();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  void _reorderColumns(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }

      final column = _columns.removeAt(oldIndex);
      _columns.insert(newIndex, column);
    });
  }

  List<Map<String, dynamic>> get _filteredOrders {
    final query = _searchQuery.trim().toLowerCase();
    final today = DateUtils.dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final sortedOrders = [..._orders];

    sortedOrders.sort((a, b) {
      final dateA = DateTime.tryParse(a['created_at']?.toString() ?? '');
      final dateB = DateTime.tryParse(b['created_at']?.toString() ?? '');

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;
      return dateB.compareTo(dateA);
    });

    return sortedOrders.where((order) {
      final status = order['order_status']?.toString() ?? '';
      final matchesStatus = _selectedStatus == 'All' ||
          status.toLowerCase() == _selectedStatus.toLowerCase();

      final rawCustomer = order['customer'];
      final customer = order['customer_name']?.toString() ??
          (rawCustomer is Map
              ? rawCustomer['name']?.toString() ??
                  rawCustomer['id']?.toString() ??
                  ''
              : rawCustomer?.toString() ?? '');

      final searchableText = [
        order['id']?.toString() ?? '',
        customer,
        status,
        order['total_amount']?.toString() ?? '',
        _formatItems(order['items']),
      ].join(' ').toLowerCase();

      final matchesSearch =
          query.isEmpty || searchableText.contains(query);

      final parsedDate =
          DateTime.tryParse(order['created_at']?.toString() ?? '')?.toLocal();
      final orderDate =
          parsedDate == null ? null : DateUtils.dateOnly(parsedDate);

      var matchesDate = true;

      if (_dateFilter == 'Today') {
        matchesDate = orderDate != null && orderDate == today;
      } else if (_dateFilter == 'Yesterday') {
        matchesDate = orderDate != null && orderDate == yesterday;
      } else if (_dateFilter == 'Custom range') {
        matchesDate = orderDate != null &&
            _startDate != null &&
            _endDate != null &&
            !orderDate.isBefore(DateUtils.dateOnly(_startDate!)) &&
            !orderDate.isAfter(DateUtils.dateOnly(_endDate!));
      }

      return matchesStatus && matchesSearch && matchesDate;
    }).toList();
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
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Orders history',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh orders',
                            onPressed: _isLoading ? null : _loadOrders,
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      _buildSearchAndFilters(context),
                      const SizedBox(height: 16),
                      if (_isLoading)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(36),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (_error != null)
                        _buildError(context)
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
                      else if (_filteredOrders.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36),
                            child: Text(
                              'No orders match your search or filters.',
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

  Widget _buildSearchAndFilters(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 600;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: isNarrow
                  ? constraints.maxWidth
                  : constraints.maxWidth * 0.48,
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search orders, customers, or items',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                            });
                          },
                          icon: const Icon(Icons.clear),
                        ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            SizedBox(
              width: isNarrow
                  ? constraints.maxWidth
                  : constraints.maxWidth * 0.24,
              child: DropdownButtonFormField<String>(
                value: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Filter by status',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'All', child: Text('All statuses')),
                  DropdownMenuItem(value: 'pending', child: Text('Pending')),
                  DropdownMenuItem(value: 'paid', child: Text('Paid')),
                  DropdownMenuItem(
                    value: 'cancelled',
                    child: Text('Cancelled'),
                  ),
                  DropdownMenuItem(value: 'failed', child: Text('Failed')),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() {
                      _selectedStatus = value;
                    });
                  }
                },
                dropdownColor: colors.surface,
              ),
            ),
            SizedBox(
              width: isNarrow
                  ? constraints.maxWidth
                  : constraints.maxWidth * 0.22,
              child: DropdownButtonFormField<String>(
                value: _dateFilter,
                decoration: const InputDecoration(
                  labelText: 'Filter by date',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'All dates',
                    child: Text('All dates'),
                  ),
                  DropdownMenuItem(value: 'Today', child: Text('Today')),
                  DropdownMenuItem(
                    value: 'Yesterday',
                    child: Text('Yesterday'),
                  ),
                  DropdownMenuItem(
                    value: 'Custom range',
                    child: Text('Custom range'),
                  ),
                ],
                onChanged: (value) {
                  if (value == null) return;

                  if (value == 'Custom range') {
                    _showCustomDateRangeDialog();
                  } else {
                    setState(() {
                      _dateFilter = value;
                      _startDate = null;
                      _endDate = null;
                    });
                  }
                },
                dropdownColor: colors.surface,
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showCustomDateRangeDialog() async {
    DateTime? dialogStartDate = _startDate;
    DateTime? dialogEndDate = _endDate;

    final result = await showDialog<_DateRangeSelection>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Select date range'),
              content: SizedBox(
                width: 380,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(
                        dialogStartDate == null
                            ? 'Choose start date'
                            : 'Start: ${_formatDate(dialogStartDate!.toIso8601String())}',
                      ),
                      onPressed: () async {
                        final pickedDate = await showDatePicker(
                          context: dialogContext,
                          initialDate: dialogStartDate ?? DateTime.now(),
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now(),
                        );

                        if (pickedDate == null) return;

                        setDialogState(() {
                          dialogStartDate = pickedDate;

                          if (dialogEndDate != null &&
                              dialogEndDate!.isBefore(pickedDate)) {
                            dialogEndDate = null;
                          }
                        });
                      },
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      icon: const Icon(Icons.event_outlined),
                      label: Text(
                        dialogEndDate == null
                            ? 'Choose end date'
                            : 'End: ${_formatDate(dialogEndDate!.toIso8601String())}',
                      ),
                      onPressed: dialogStartDate == null
                          ? null
                          : () async {
                              final pickedDate = await showDatePicker(
                                context: dialogContext,
                                initialDate: dialogEndDate ?? dialogStartDate!,
                                firstDate: dialogStartDate!,
                                lastDate: DateTime.now(),
                              );

                              if (pickedDate == null) return;

                              setDialogState(() {
                                dialogEndDate = pickedDate;
                              });
                            },
                    ),
                    if (dialogStartDate == null) ...[
                      const SizedBox(height: 12),
                      Text(
                        'Choose a start date to enable the end date.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color:
                                  Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: dialogStartDate == null || dialogEndDate == null
                      ? null
                      : () {
                          Navigator.of(dialogContext).pop(
                            _DateRangeSelection(
                              startDate: dialogStartDate!,
                              endDate: dialogEndDate!,
                            ),
                          );
                        },
                  child: const Text('Apply'),
                ),
              ],
            );
          },
        );
      },
    );

    if (!mounted || result == null) return;

    setState(() {
      _startDate = result.startDate;
      _endDate = result.endDate;
      _dateFilter = 'Custom range';
    });
  }

  Widget _buildError(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              _error ?? 'Unable to load orders.',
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
    );
  }

  Widget _buildOrdersTable(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final filteredOrders = _filteredOrders;

    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth < _minimumTableWidth
            ? _minimumTableWidth
            : constraints.maxWidth;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: tableWidth,
            child: Column(
              children: [
                Container(
                  width: tableWidth,
                  height: 58,
                  color: colors.surfaceContainerHighest,
                  child: ReorderableListView.builder(
                    scrollDirection: Axis.horizontal,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    buildDefaultDragHandles: false,
                    itemCount: _columns.length,
                    onReorder: _reorderColumns,
                    itemBuilder: (context, index) {
                      final column = _columns[index];
                      final columnWidth = tableWidth * column.flex / 100;

                      return ReorderableDelayedDragStartListener(
                        key: ValueKey(column.keyName),
                        index: index,
                        child: SizedBox(
                          width: columnWidth,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            child: _OrderColumn(title: column.title),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                for (final entry in filteredOrders.asMap().entries)
                  _buildOrderRow(context, entry.value, theme, entry.key + 1),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderRow(
    BuildContext context,
    Map<String, dynamic> order,
    ThemeData theme,
    int rowNumber,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        children: [
          for (final column in _columns)
            _buildOrderCell(context, column, order, rowNumber),
        ],
      ),
    );
  }

  Widget _buildOrderCell(
    BuildContext context,
    _OrderColumnDefinition column,
    Map<String, dynamic> order,
    int rowNumber,
  ) {
    final rawCustomer = order['customer'];
    final customer = order['customer_name']?.toString() ??
        (rawCustomer is Map
            ? rawCustomer['name']?.toString() ??
                rawCustomer['id']?.toString() ??
                '—'
            : rawCustomer?.toString() ?? '—');

    switch (column.keyName) {
      case 'date':
        return _OrderCell(
          value: _formatDate(order['created_at']?.toString()),
          flex: column.flex,
        );

      case 'customer':
        return _OrderCell(value: customer, flex: column.flex);

      case 'id':
        return _OrderCell(value: '#$rowNumber', flex: column.flex);

      case 'items':
        return _OrderCell(
          value: _formatItems(order['items']),
          flex: column.flex,
        );

      case 'amount':
        final amount = order['total_amount']?.toString() ?? '—';
        final currency = order['currency']?.toString() ?? '';

        return _OrderCell(
          value: '$amount $currency'.trim(),
          flex: column.flex,
        );

      case 'status':
        final status = order['order_status']?.toString() ?? '—';
        return _OrderStatusCell(status: status, flex: column.flex);

      case 'action':
        return Expanded(
          flex: column.flex,
          child: Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'View order details',
              onPressed: () => _showOrderDetails(context, order, rowNumber),
              icon: const Icon(Icons.visibility_outlined),
            ),
          ),
        );

      default:
        return _OrderCell(value: '—', flex: column.flex);
    }
  }

  void _showOrderDetails(
    BuildContext context,
    Map<String, dynamic> order,
    int rowNumber,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final rawCustomer = order['customer'];
    final customer = order['customer_name']?.toString() ??
        (rawCustomer is Map
            ? rawCustomer['name']?.toString() ??
                rawCustomer['id']?.toString() ??
                '—'
            : rawCustomer?.toString() ?? '—');

    final amount = order['total_amount']?.toString() ?? '—';
    final currency = order['currency']?.toString() ?? '';
    final status = order['order_status']?.toString() ?? '—';
    final rawItems = order['items'];
    final orderItems =
        rawItems is List ? rawItems.whereType<Map>().toList() : <Map>[];

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: colors.surface,
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
          contentPadding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          title: Row(
            children: [
              Expanded(
                child: Text(
                  'Order #$rowNumber',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Chip(label: Text(status)),
            ],
          ),
          content: SizedBox(
            width: 480,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _OrderDetailLine(
                    label: 'Date',
                    value: _formatDate(order['created_at']?.toString()),
                  ),
                  _OrderDetailLine(label: 'Customer', value: customer),
                  const SizedBox(height: 16),
                  Text(
                    'Items',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (orderItems.isEmpty)
                    Text(
                      'No item details available.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    )
                  else
                    ...orderItems.map((item) {
                      final name = item['item_name']?.toString() ?? 'Item';
                      final quantity =
                          int.tryParse(item['quantity']?.toString() ?? '') ?? 0;
                      final unitPrice =
                          double.tryParse(item['unit_price']?.toString() ?? '') ??
                              0;
                      final subtotal =
                          double.tryParse(item['sub_total']?.toString() ?? '') ??
                              unitPrice * quantity;

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    name,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '$quantity × ${currency.isEmpty ? '' : '$currency '}${unitPrice.toStringAsFixed(2)}',
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 16),
                            Text(
                              '${currency.isEmpty ? '' : '$currency '}${subtotal.toStringAsFixed(2)}',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  const Divider(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Total amount',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Text(
                        '$amount $currency'.trim(),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: colors.primary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  String _formatItems(dynamic rawItems) {
    if (rawItems is! List || rawItems.isEmpty) return '—';

    final formattedItems = rawItems
        .map((item) {
          if (item is! Map) return '';

          final name = item['item_name']?.toString() ?? 'Item';
          final quantity = item['quantity']?.toString() ?? '1';
          return '$name × $quantity';
        })
        .where((item) => item.isNotEmpty)
        .join(', ');

    return formattedItems.isEmpty ? '—' : formattedItems;
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return '—';

    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value;

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}

class _DateRangeSelection {
  const _DateRangeSelection({
    required this.startDate,
    required this.endDate,
  });

  final DateTime startDate;
  final DateTime endDate;
}

class _OrderColumnDefinition {
  const _OrderColumnDefinition({
    required this.keyName,
    required this.title,
    required this.flex,
  });

  final String keyName;
  final String title;
  final int flex;
}

class _OrderColumn extends StatelessWidget {
  const _OrderColumn({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Align(
      alignment: Alignment.centerLeft,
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
      case 'paid':
        backgroundColor = Colors.green.withValues(alpha: 0.16);
        foregroundColor = Colors.green.shade700;
        break;
      case 'failed':
      case 'cancelled':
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

class _OrderDetailLine extends StatelessWidget {
  const _OrderDetailLine({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: RichText(
        text: TextSpan(
          style: Theme.of(context).textTheme.bodyMedium,
          children: [
            TextSpan(
              text: '$label: ',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            TextSpan(text: value),
          ],
        ),
      ),
    );
  }
}