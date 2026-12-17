import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/data/service/merchant_api_service.dart';
import 'package:bizsoft_frontend_framework/modules/common_setup/merchant/presentation/controller/merchant_profile_provider.dart';

class SettlementPage extends ConsumerStatefulWidget {
  const SettlementPage({
    super.key,
    required this.apiService,
  });

  final MerchantApiService apiService;

  @override
  ConsumerState<SettlementPage> createState() => _SettlementPageState();
}

class _SettlementPageState extends ConsumerState<SettlementPage> {
  bool _isLoading = true;
  String? _error;
  List<Map<String, dynamic>> _settlements = [];

  final TextEditingController _searchController = TextEditingController();

  String _searchQuery = '';
  String _selectedStatus = 'All';
  String _dateFilter = 'All dates';
  DateTime? _startDate;
  DateTime? _endDate;

  @override
  void initState() {
    super.initState();
    _loadSettlements();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSettlements() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final token = ref.read(merchantTokenProvider);

      if (token == null || token.isEmpty) {
        throw Exception('Merchant token is missing. Please sign in again.');
      }

      final settlements = await widget.apiService.fetchSettlements(
        token: token,
      );

      if (!mounted) return;

      setState(() {
        _settlements = settlements;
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

  List<Map<String, dynamic>> get _filteredSettlements {
    final query = _searchQuery.trim().toLowerCase();
    final filtered = [..._settlements];

    filtered.sort((a, b) {
      final dateA = _settlementDate(a);
      final dateB = _settlementDate(b);

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;
      return dateB.compareTo(dateA);
    });

    final now = DateTime.now();
    final today = DateUtils.dateOnly(now);
    final yesterday = today.subtract(const Duration(days: 1));

    return filtered.where((settlement) {
      final status =
          settlement['settlement_status']?.toString().toLowerCase() ?? '';

      final matchesStatus = _selectedStatus == 'All' ||
          status == _selectedStatus.toLowerCase();

      final searchableText = [
        settlement['id']?.toString() ?? '',
        settlement['total_order_count']?.toString() ?? '',
        settlement['total_amount']?.toString() ?? '',
        settlement['total_fee_amount']?.toString() ?? '',
        settlement['payout_amount']?.toString() ?? '',
        status,
        settlement['scheduled_date']?.toString() ?? '',
        settlement['settlement_date']?.toString() ?? '',
        settlement['transferred_at']?.toString() ?? '',
      ].join(' ').toLowerCase();

      final matchesSearch =
          query.isEmpty || searchableText.contains(query);

      final date = _settlementDate(settlement);
      final settlementDay = date == null ? null : DateUtils.dateOnly(date);

      var matchesDate = true;

      if (_dateFilter == 'Today') {
        matchesDate = settlementDay != null && settlementDay == today;
      } else if (_dateFilter == 'Yesterday') {
        matchesDate =
            settlementDay != null && settlementDay == yesterday;
      } else if (_dateFilter == 'Custom range') {
        matchesDate = settlementDay != null;

        if (matchesDate && _startDate != null) {
          matchesDate =
              !settlementDay!.isBefore(DateUtils.dateOnly(_startDate!));
        }

        if (matchesDate && _endDate != null) {
          matchesDate =
              !settlementDay!.isAfter(DateUtils.dateOnly(_endDate!));
        }
      }

      return matchesStatus && matchesSearch && matchesDate;
    }).toList();
  }

  DateTime? _settlementDate(Map<String, dynamic> settlement) {
    final value = settlement['settlement_date'] ??
        settlement['scheduled_date'] ??
        settlement['created_at'];

    return DateTime.tryParse(value?.toString() ?? '')?.toLocal();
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
                'Settlements',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Review your settlement amounts, dates, and status.',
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
                              'Settlement history',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colors.onSurface,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Refresh settlements',
                            onPressed: _isLoading ? null : _loadSettlements,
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
                      else if (_settlements.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36),
                            child: Text(
                              'No settlement information to display',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      else if (_filteredSettlements.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 36),
                            child: Text(
                              'No settlements match your search or filters.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ),
                        )
                      else
                        _buildTable(context),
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
        final isNarrow = constraints.maxWidth < 700;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            SizedBox(
              width: isNarrow
                  ? constraints.maxWidth
                  : constraints.maxWidth * 0.40,
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search settlements',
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
                  : constraints.maxWidth * 0.25,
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
                  DropdownMenuItem(value: 'scheduled', child: Text('Scheduled')),
                  DropdownMenuItem(value: 'processing', child: Text('Processing')),
                  DropdownMenuItem(value: 'completed', child: Text('Completed')),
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
                  : constraints.maxWidth * 0.29,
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

                  setState(() {
                    _dateFilter = value;
                    if (value != 'Custom range') {
                      _startDate = null;
                      _endDate = null;
                    }
                  });
                },
                dropdownColor: colors.surface,
              ),
            ),
            if (_dateFilter == 'Custom range') ...[
              SizedBox(
                width: isNarrow
                    ? constraints.maxWidth
                    : constraints.maxWidth * 0.30,
                child: _DatePickerField(
                  label: 'Start date',
                  selectedDate: _startDate,
                  firstDate: DateTime(2000),
                  lastDate: _endDate ?? DateTime.now(),
                  onSelected: (date) {
                    setState(() {
                      _startDate = date;
                      if (_endDate != null && _endDate!.isBefore(date)) {
                        _endDate = null;
                      }
                    });
                  },
                  onClear: _startDate == null
                      ? null
                      : () => setState(() => _startDate = null),
                ),
              ),
              SizedBox(
                width: isNarrow
                    ? constraints.maxWidth
                    : constraints.maxWidth * 0.30,
                child: _DatePickerField(
                  label: 'End date',
                  selectedDate: _endDate,
                  firstDate: _startDate ?? DateTime(2000),
                  lastDate: DateTime.now(),
                  onSelected: (date) {
                    setState(() {
                      _endDate = date;
                    });
                  },
                  onClear: _endDate == null
                      ? null
                      : () => setState(() => _endDate = null),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildError(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              _error ?? 'Unable to load settlements.',
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.error),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: _loadSettlements,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTable(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final settlements = _filteredSettlements;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: SizedBox(
        width: 1300,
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
                  _SettlementColumn(title: 'Settlement ID', flex: 10),
                  _SettlementColumn(title: 'Orders', flex: 8),
                  _SettlementColumn(title: 'Total amount', flex: 12),
                  _SettlementColumn(title: 'Fee', flex: 10),
                  _SettlementColumn(title: 'Payout amount', flex: 12),
                  _SettlementColumn(title: 'Scheduled date', flex: 12),
                  _SettlementColumn(title: 'Settlement date', flex: 12),
                  _SettlementColumn(title: 'Status', flex: 10),
                  _SettlementColumn(title: 'Transferred at', flex: 14),
                ],
              ),
            ),
            for (final settlement in settlements)
              _buildSettlementRow(settlement, theme),
          ],
        ),
      ),
    );
  }

  Widget _buildSettlementRow(
    Map<String, dynamic> settlement,
    ThemeData theme,
  ) {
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
          _SettlementCell(
            value: '#${settlement['id'] ?? '—'}',
            flex: 10,
          ),
          _SettlementCell(
            value: settlement['total_order_count']?.toString() ?? '0',
            flex: 8,
          ),
          _SettlementCell(
            value: settlement['total_amount']?.toString() ?? '—',
            flex: 12,
          ),
          _SettlementCell(
            value: settlement['total_fee_amount']?.toString() ?? '—',
            flex: 10,
          ),
          _SettlementCell(
            value: settlement['payout_amount']?.toString() ?? '—',
            flex: 12,
          ),
          _SettlementCell(
            value: _formatDate(settlement['scheduled_date']?.toString()),
            flex: 12,
          ),
          _SettlementCell(
            value: _formatDate(settlement['settlement_date']?.toString()),
            flex: 12,
          ),
          _SettlementCell(
            value: settlement['settlement_status']?.toString() ?? '—',
            flex: 10,
          ),
          _SettlementCell(
            value: _formatDateTime(settlement['transferred_at']?.toString()),
            flex: 14,
          ),
        ],
      ),
    );
  }

  String _formatDate(String? value) {
    if (value == null || value.isEmpty) return '—';

    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value;

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(String? value) {
    if (value == null || value.isEmpty) return '—';

    final date = DateTime.tryParse(value)?.toLocal();
    if (date == null) return value;

    final datePart = _formatDate(date.toIso8601String());
    final timePart =
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';

    return '$datePart $timePart';
  }
}

class _DatePickerField extends StatelessWidget {
  const _DatePickerField({
    required this.label,
    required this.selectedDate,
    required this.onSelected,
    required this.firstDate,
    required this.lastDate,
    this.onClear,
  });

  final String label;
  final DateTime? selectedDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final ValueChanged<DateTime> onSelected;
  final VoidCallback? onClear;

  String _dateLabel(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month_outlined),
            label: Text(
              selectedDate == null ? label : _dateLabel(selectedDate!),
              overflow: TextOverflow.ellipsis,
            ),
            onPressed: () async {
              final initialDate = selectedDate ?? lastDate;
              final pickedDate = await showDatePicker(
                context: context,
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: lastDate,
              );

              if (pickedDate != null) {
                onSelected(pickedDate);
              }
            },
          ),
        ),
        if (onClear != null)
          IconButton(
            tooltip: 'Clear $label',
            onPressed: onClear,
            icon: const Icon(Icons.close),
          ),
      ],
    );
  }
}

class _SettlementColumn extends StatelessWidget {
  const _SettlementColumn({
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

class _SettlementCell extends StatelessWidget {
  const _SettlementCell({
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