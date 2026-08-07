import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../providers/budget_providers.dart';
import 'budget_form_screen.dart';

class BudgetDetailScreen extends ConsumerWidget {
  const BudgetDetailScreen({super.key, required this.budgetId});

  static String routeFor(String id) => '/budgets/$id';

  final String budgetId;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete budget?',
      message: 'This removes the budget and its tracking.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(budgetRepositoryProvider).delete(budgetId);
    if (context.mounted) {
      context.pop();
      await AppDialogs.showSnack(context, 'Budget deleted');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusesAsync = ref.watch(budgetStatusesProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return statusesAsync.when(
      loading: () =>
          const AppPage(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => AppPage(
        appBar: AppBar(title: const Text('Budget')),
        child: Center(child: Text('$e')),
      ),
      data: (statuses) {
        final status = statuses
            .where((s) => s.budget.id == budgetId)
            .firstOrNull;
        if (status == null) {
          return AppPage(
            appBar: AppBar(title: const Text('Budget')),
            child: const EmptyState(
              icon: Icons.track_changes,
              title: 'Budget not found',
            ),
          );
        }
        final budget = status.budget;
        return AppPage(
          appBar: AppBar(
            title: Text(budget.name),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    context.push(BudgetFormScreen.routeFor(id: budget.id)),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 32),
            children: [
              _BudgetStatusCard(status: status, currency: currency),
              const SizedBox(height: 24),
              _TransactionsInWindow(budgetId: budget.id, currency: currency),
            ],
          ),
        );
      },
    );
  }
}

class _BudgetStatusCard extends StatelessWidget {
  const _BudgetStatusCard({required this.status, required this.currency});

  final BudgetStatus status;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final budget = status.budget;
    final barColor = status.isOverspent ? scheme.error : scheme.primary;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            budget.name,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${budget.period.label} · starts ${Formatters.shortDate(budget.startDate)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                Formatters.currency(status.spent, currency),
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: barColor,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'of ${Formatters.currency(budget.amount, currency)}',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  status.isOverspent
                      ? '${Formatters.currency(status.remaining.abs(), currency)} over'
                      : '${Formatters.currency(status.remaining, currency)} left',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: status.isOverspent ? scheme.error : scheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: status.progress.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: scheme.surfaceContainerHighest,
              color: barColor,
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '${status.percentUsed.toStringAsFixed(0)}% used',
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TransactionsInWindow extends ConsumerWidget {
  const _TransactionsInWindow({required this.budgetId, required this.currency});

  final String budgetId;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusesAsync = ref.watch(budgetStatusesProvider);
    final categoriesAsync = ref.watch(categoriesProvider);

    return statusesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('$e')),
      data: (statuses) {
        final status = statuses
            .where((s) => s.budget.id == budgetId)
            .firstOrNull;
        if (status == null) return const SizedBox.shrink();
        final window = status.budget.window;
        final transactionsAsync = ref.watch(
          transactionsBetweenProvider(window),
        );
        return transactionsAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (e, _) => Center(child: Text('$e')),
          data: (transactions) {
            final filtered = transactions
                .where(
                  (t) =>
                      status.budget.categoryId == null ||
                      t.categoryId == status.budget.categoryId,
                )
                .toList();
            if (filtered.isEmpty) {
              return const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No spending in this period',
              );
            }
            final categories = categoriesAsync.value ?? const [];
            final byId = {for (final c in categories) c.id: c};
            return AppCard(
              child: Column(
                children: [
                  for (final t in filtered)
                    TransactionTile(
                      icon: byId[t.categoryId]?.icon ?? 'category',
                      title: t.displayTitle,
                      subtitle: byId[t.categoryId]?.name ?? 'Uncategorized',
                      amount: t.amount,
                      currencyCode: currency,
                      isIncome: false,
                      showDivider: true,
                      onTap: () =>
                          context.push(TransactionDetailScreen.routeFor(t.id)),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
