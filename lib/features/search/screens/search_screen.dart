import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../budgets/providers/budget_providers.dart';
import '../../debts/providers/debt_providers.dart';
import '../../goals/providers/goal_providers.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../wallets/providers/wallet_providers.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  static const String routePath = '/search';

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) => setState(() => _query = value.trim());

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return AppPage(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 16),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            decoration: InputDecoration(
              hintText: 'Search transactions, wallets, goals…',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _query.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () {
                        _controller.clear();
                        setState(() => _query = '');
                      },
                    ),
              filled: true,
              fillColor: scheme.surfaceContainerHighest,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ),
      child: _query.isEmpty ? const _SearchHint() : _Results(query: _query),
    );
  }
}

class _SearchHint extends StatelessWidget {
  const _SearchHint();

  @override
  Widget build(BuildContext context) {
    return const EmptyState(
      icon: Icons.search,
      title: 'Search Matumizi Leo',
      subtitle: 'Find any transaction, wallet, budget, goal or debt.',
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.query});

  final String query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final q = query.toLowerCase();
    final transactions = ref.watch(transactionsProvider).value ?? const [];
    final wallets = ref.watch(allWalletsProvider).value ?? const [];
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final budgets = ref.watch(budgetsProvider).value ?? const [];
    final goals = ref.watch(goalsProvider).value ?? const [];
    final debts = ref.watch(debtsProvider).value ?? const [];
    final currency = ref.watch(settingsProvider).currencyCode;

    final catById = {for (final c in categories) c.id: c};
    final walletById = {for (final w in wallets) w.id: w};

    final matchedTx = transactions.where((t) {
      final cat = t.categoryId == null ? null : catById[t.categoryId];
      final wallet = walletById[t.walletId];
      return t.displayTitle.toLowerCase().contains(q) ||
          (t.notes?.toLowerCase().contains(q) ?? false) ||
          (cat?.name.toLowerCase().contains(q) ?? false) ||
          (wallet?.name.toLowerCase().contains(q) ?? false);
    }).toList()..sort((a, b) => b.date.compareTo(a.date));

    final matchedWallets = wallets
        .where((w) => w.name.toLowerCase().contains(q))
        .toList();
    final matchedCategories = categories
        .where((c) => c.name.toLowerCase().contains(q))
        .toList();
    final matchedBudgets = budgets
        .where((b) => b.name.toLowerCase().contains(q))
        .toList();
    final matchedGoals = goals
        .where((g) => g.name.toLowerCase().contains(q))
        .toList();
    final matchedDebts = debts
        .where((d) => d.title.toLowerCase().contains(q))
        .toList();

    final total =
        matchedTx.length +
        matchedWallets.length +
        matchedCategories.length +
        matchedBudgets.length +
        matchedGoals.length +
        matchedDebts.length;

    if (total == 0) {
      return const EmptyState(
        icon: Icons.search_off,
        title: 'No results',
        subtitle: 'Try a different keyword.',
      );
    }

    return ListView(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.only(top: 8, bottom: 32),
      children: [
        Text(
          '$total result${total == 1 ? '' : 's'}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        if (matchedTx.isNotEmpty) ...[
          Text('Transactions', style: _sectionStyle(theme)),
          const SizedBox(height: 4),
          AppCard(
            child: Column(
              children: [
                for (var i = 0; i < matchedTx.length; i++)
                  TransactionTile(
                    icon: _catIcon(catById, matchedTx[i]),
                    title: matchedTx[i].displayTitle,
                    subtitle: _catName(catById, matchedTx[i]),
                    amount: matchedTx[i].amount,
                    currencyCode: currency,
                    isIncome: matchedTx[i].isIncome,
                    showDivider: i < matchedTx.length - 1,
                    onTap: () => context.push(
                      TransactionDetailScreen.routeFor(matchedTx[i].id),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (matchedWallets.isNotEmpty) ...[
          Text('Wallets', style: _sectionStyle(theme)),
          const SizedBox(height: 4),
          AppCard(
            child: Column(
              children: [
                for (var i = 0; i < matchedWallets.length; i++)
                  ListTile(
                    leading: CategoryIcon(
                      icon: _walletIcon(matchedWallets[i].icon),
                      color: matchedWallets[i].color,
                      size: 40,
                    ),
                    title: Text(matchedWallets[i].name),
                    subtitle: Text(
                      Formatters.currency(matchedWallets[i].balance, currency),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/wallets/${matchedWallets[i].id}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (matchedCategories.isNotEmpty) ...[
          Text('Categories', style: _sectionStyle(theme)),
          const SizedBox(height: 4),
          AppCard(
            child: Column(
              children: [
                for (final c in matchedCategories)
                  ListTile(
                    leading: CategoryIcon(
                      icon: ColorUtils.iconFromName(c.icon),
                      color: c.color,
                      size: 40,
                    ),
                    title: Text(c.name),
                    subtitle: Text(
                      c.type == CategoryType.income ? 'Income' : 'Expense',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.push('/transactions'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (matchedBudgets.isNotEmpty) ...[
          Text('Budgets', style: _sectionStyle(theme)),
          const SizedBox(height: 4),
          AppCard(
            child: Column(
              children: [
                for (final b in matchedBudgets)
                  ListTile(
                    leading: const Icon(Icons.track_changes),
                    title: Text(b.name),
                    subtitle: Text(
                      Formatters.compactCurrency(b.amount, currency),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/budgets/${b.id}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (matchedGoals.isNotEmpty) ...[
          Text('Goals', style: _sectionStyle(theme)),
          const SizedBox(height: 4),
          AppCard(
            child: Column(
              children: [
                for (final g in matchedGoals)
                  ListTile(
                    leading: CategoryIcon(
                      icon: ColorUtils.iconFromName(g.icon),
                      color: g.color,
                      size: 40,
                    ),
                    title: Text(g.name),
                    subtitle: Text(
                      Formatters.compactCurrency(g.targetAmount, currency),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/goals/${g.id}'),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
        if (matchedDebts.isNotEmpty) ...[
          Text('Debts', style: _sectionStyle(theme)),
          const SizedBox(height: 4),
          AppCard(
            child: Column(
              children: [
                for (final d in matchedDebts)
                  ListTile(
                    leading: const Icon(Icons.swap_horiz),
                    title: Text(d.title),
                    subtitle: Text(Formatters.currency(d.remaining, currency)),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/debts/${d.id}'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  String _catIcon(Map<String, CategoryModel> byId, TransactionModel t) {
    final c = t.categoryId == null ? null : byId[t.categoryId];
    return c?.icon ?? 'category';
  }

  String _catName(Map<String, CategoryModel> byId, TransactionModel t) {
    final c = t.categoryId == null ? null : byId[t.categoryId];
    return c?.name ?? 'Uncategorized';
  }

  IconData _walletIcon(String? name) => ColorUtils.iconFromName(name);

  TextStyle _sectionStyle(ThemeData theme) =>
      theme.textTheme.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        color: theme.colorScheme.primary,
      ) ??
      const TextStyle(fontWeight: FontWeight.w700);
}
