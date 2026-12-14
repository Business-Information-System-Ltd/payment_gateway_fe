import 'package:flutter/material.dart';

class SettlementPage extends StatelessWidget {
  const SettlementPage({super.key});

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
                      Text(
                        'Settlement history',
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 16),
                      SingleChildScrollView(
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
                                    _SettlementColumn(
                                      title: 'Settlement ID',
                                      flex: 12,
                                    ),
                                    _SettlementColumn(
                                      title: 'Orders',
                                      flex: 8,
                                    ),
                                    _SettlementColumn(
                                      title: 'Total amount',
                                      flex: 12,
                                    ),
                                    _SettlementColumn(
                                      title: 'Fee',
                                      flex: 10,
                                    ),
                                    _SettlementColumn(
                                      title: 'Payout amount',
                                      flex: 12,
                                    ),
                                    _SettlementColumn(
                                      title: 'Scheduled date',
                                      flex: 12,
                                    ),
                                    _SettlementColumn(
                                      title: 'Settlement date',
                                      flex: 12,
                                    ),
                                    _SettlementColumn(
                                      title: 'Status',
                                      flex: 10,
                                    ),
                                    _SettlementColumn(
                                      title: 'Transferred at',
                                      flex: 12,
                                    ),
                                  ],
                                ),
                              ),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 36),
                                child: Center(
                                  child: Text(
                                    'No settlement information to display',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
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