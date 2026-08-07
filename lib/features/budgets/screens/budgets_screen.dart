import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/status_pill.dart';
import '../providers/budget_providers.dart';
import 'budget_detail_screen.dart';
import 'budget_form_screen.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  static const String routePath = '/budgets';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusesAsync = ref.watch(budgetStatusesProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return AppPage(
      appBar: AppBar(
        title: const Text('Budgets'),
        actions: [
          IconButton(
            tooltip: 'Add budget',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(BudgetFormScreen.routeFor()),
          ),
        ],
      ),
      floatingActionButton: NeumorphicFab(
        onPressed: () => context.push(BudgetFormScreen.routeFor()),
        child: const Icon(Icons.add),
      ),
      child: statusesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (statuses) {
          if (statuses.isEmpty) {
            return EmptyState(
              icon: Icons.track_changes,
              title: 'No budgets yet',
              subtitle: 'Create a budget to keep your spending on track.',
              actionLabel: 'Create budget',
              onAction: () => context.push(BudgetFormScreen.routeFor()),
            );
          }
          return ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              for (final status in statuses)
                _BudgetCard(status: status, currency: currency),
            ],
          );
        },
      ),
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.status, required this.currency});

  final BudgetStatus status;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final budget = status.budget;
    final barColor = status.isOverspent ? scheme.error : scheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push(BudgetDetailScreen.routeFor(budget.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    budget.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusPill(
                  label: status.isOverspent
                      ? 'Over budget'
                      : '${status.percentUsed.toStringAsFixed(0)}% used',
                  color: status.isOverspent
                      ? scheme.error
                      : status.percentUsed >= 80
                      ? Colors.orange
                      : scheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.currency(status.spent, currency),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: barColor,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'of ${Formatters.currency(budget.amount, currency)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                Text(
                  budget.period.label,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: status.progress.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: barColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
