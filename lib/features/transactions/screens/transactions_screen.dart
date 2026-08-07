import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../wallets/models/wallet_model.dart';
import '../../wallets/providers/wallet_providers.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_providers.dart';
import 'transaction_detail_screen.dart';
import 'transaction_form_screen.dart';

enum _Filter { all, income, expense }

/// All transactions, grouped by day, with income/expense/wallet filters.
class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  _Filter _filter = _Filter.all;
  String? _walletId;

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final walletsAsync = ref.watch(activeWalletsProvider);
    final categoriesAsync = ref.watch(categoriesProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return AppPage(
      scrollable: false,
      appBar: AppBar(
        title: const Text('Transactions'),
        actions: [
          IconButton(
            tooltip: 'Search',
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      floatingActionButton: NeumorphicFab(
        onPressed: () => context.push(TransactionFormScreen.routeFor()),
        child: const Icon(Icons.add),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          _FilterChips(
            filter: _filter,
            onChanged: (f) => setState(() => _filter = f),
          ),
          const SizedBox(height: 8),
          _WalletDropdown(
            wallets: walletsAsync.value ?? const [],
            selected: _walletId,
            onChanged: (id) => setState(() => _walletId = id),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: transactionsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('$e')),
              data: (transactions) {
                final filtered = transactions
                    .where(
                      (t) => switch (_filter) {
                        _Filter.all => true,
                        _Filter.income => t.isIncome,
                        _Filter.expense => !t.isIncome,
                      },
                    )
                    .where((t) => _walletId == null || t.walletId == _walletId)
                    .toList();

                if (filtered.isEmpty) {
                  return EmptyState(
                    icon: Icons.receipt_long_outlined,
                    title: 'No transactions',
                    subtitle: 'Tap + to add your first income or expense.',
                    actionLabel: 'Add transaction',
                    onAction: () =>
                        context.push(TransactionFormScreen.routeFor()),
                  );
                }

                final categories = categoriesAsync.value ?? const [];
                final byId = {for (final c in categories) c.id: c};
                final grouped = _groupByDay(filtered);

                return ListView(
                  padding: const EdgeInsets.only(bottom: 96),
                  children: [
                    for (final (label, dayTxns) in grouped) ...[
                      _DayHeader(label: label),
                      for (final t in dayTxns)
                        TransactionTile(
                          icon: byId[t.categoryId]?.icon ?? 'category',
                          title: t.displayTitle,
                          subtitle: byId[t.categoryId]?.name ?? 'Uncategorized',
                          amount: t.amount,
                          currencyCode: currency,
                          isIncome: t.isIncome,
                          showDivider: true,
                          onTap: () => context.push(
                            TransactionDetailScreen.routeFor(t.id),
                          ),
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<(String, List<TransactionModel>)> _groupByDay(
    List<TransactionModel> transactions,
  ) {
    final grouped = <String, List<TransactionModel>>{};
    for (final t in transactions) {
      final label = Formatters.relativeDay(t.date);
      grouped.putIfAbsent(label, () => []).add(t);
    }
    return grouped.entries.map((e) => (e.key, e.value)).toList();
  }
}

class _FilterChips extends StatelessWidget {
  const _FilterChips({required this.filter, required this.onChanged});

  final _Filter filter;
  final ValueChanged<_Filter> onChanged;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final (value, label) in [
          (_Filter.all, 'All'),
          (_Filter.income, 'Income'),
          (_Filter.expense, 'Expenses'),
        ])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(label),
              selected: filter == value,
              onSelected: (_) => onChanged(value),
              showCheckmark: false,
              selectedColor: scheme.primary,
              labelStyle: TextStyle(
                color: filter == value ? scheme.onPrimary : scheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }
}

class _WalletDropdown extends StatelessWidget {
  const _WalletDropdown({
    required this.wallets,
    required this.selected,
    required this.onChanged,
  });

  final List<WalletModel> wallets;
  final String? selected;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    if (wallets.isEmpty) return const SizedBox.shrink();
    return DropdownButtonHideUnderline(
      child: DropdownButton<String?>(
        value: selected,
        hint: const Text('All wallets'),
        icon: const Icon(Icons.expand_more),
        items: [
          const DropdownMenuItem<String?>(
            value: null,
            child: Text('All wallets'),
          ),
          for (final w in wallets)
            DropdownMenuItem<String?>(value: w.id, child: Text(w.name)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}

class _DayHeader extends StatelessWidget {
  const _DayHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 18, 4, 6),
      child: Text(
        label,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
