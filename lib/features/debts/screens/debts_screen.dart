import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/status_pill.dart';
import '../models/debt_model.dart';
import '../providers/debt_providers.dart';
import 'debt_detail_screen.dart';
import 'debt_form_screen.dart';

class DebtsScreen extends ConsumerWidget {
  const DebtsScreen({super.key});

  static const String routePath = '/debts';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtsAsync = ref.watch(debtsProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return AppPage(
      appBar: AppBar(
        title: const Text('Debts'),
        actions: [
          IconButton(
            tooltip: 'Add debt',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(DebtFormScreen.routeFor()),
          ),
        ],
      ),
      floatingActionButton: NeumorphicFab(
        onPressed: () => context.push(DebtFormScreen.routeFor()),
        child: const Icon(Icons.add),
      ),
      child: debtsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (debts) {
          final active = debts.where((d) => !d.isSettled).toList();
          final settled = debts.where((d) => d.isSettled).toList();
          if (debts.isEmpty) {
            return EmptyState(
              icon: Icons.swap_horiz_rounded,
              title: 'No debts yet',
              subtitle: 'Track money you owe or money people owe you.',
              actionLabel: 'Add debt',
              onAction: () => context.push(DebtFormScreen.routeFor()),
            );
          }
          return ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              if (active.isNotEmpty) ...[
                for (final debt in active)
                  _DebtCard(debt: debt, currency: currency),
              ],
              if (settled.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  'Settled',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                for (final debt in settled)
                  _DebtCard(debt: debt, currency: currency, settled: true),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _DebtCard extends StatelessWidget {
  const _DebtCard({
    required this.debt,
    required this.currency,
    this.settled = false,
  });

  final DebtModel debt;
  final String currency;
  final bool settled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBorrowed = debt.direction == DebtDirection.borrowed;
    final color = settled
        ? scheme.onSurfaceVariant
        : (isBorrowed ? scheme.error : scheme.primary);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push(DebtDetailScreen.routeFor(debt.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    isBorrowed ? Icons.arrow_upward : Icons.arrow_downward,
                    size: 22,
                    color: color,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        debt.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (debt.dueDate != null)
                        Text(
                          'Due ${Formatters.shortDate(debt.dueDate!)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: debt.isOverdue
                                ? scheme.error
                                : scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                StatusPill(
                  label: settled
                      ? 'Settled'
                      : debt.isOverdue
                      ? 'Overdue'
                      : isBorrowed
                      ? 'Owing'
                      : 'Owed to me',
                  color: settled
                      ? scheme.onSurfaceVariant
                      : debt.isOverdue
                      ? scheme.error
                      : isBorrowed
                      ? scheme.error
                      : scheme.primary,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.currency(debt.remaining, currency),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: settled ? scheme.onSurfaceVariant : color,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'of ${Formatters.currency(debt.totalAmount, currency)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (!settled)
                  Text(
                    '${debt.progress * 100 >= 99.5 ? 100 : (debt.progress * 100).toStringAsFixed(0)}% paid',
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
                value: debt.progress.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: settled ? scheme.onSurfaceVariant : color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
