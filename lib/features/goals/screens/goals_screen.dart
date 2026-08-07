import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/section_header.dart';
import '../models/goal_model.dart';
import '../providers/goal_providers.dart';
import 'goal_detail_screen.dart';
import 'goal_form_screen.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  static const String routePath = '/goals';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return AppPage(
      appBar: AppBar(
        title: const Text('Savings goals'),
        actions: [
          IconButton(
            tooltip: 'Add goal',
            icon: const Icon(Icons.add),
            onPressed: () => context.push(GoalFormScreen.routeFor()),
          ),
        ],
      ),
      floatingActionButton: NeumorphicFab(
        onPressed: () => context.push(GoalFormScreen.routeFor()),
        child: const Icon(Icons.add),
      ),
      child: goalsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (goals) {
          final active = goals.where((g) => !g.isCompleted).toList();
          final completed = goals.where((g) => g.isCompleted).toList();
          if (goals.isEmpty) {
            return EmptyState(
              icon: Icons.flag_outlined,
              title: 'No goals yet',
              subtitle: 'Save toward something that matters to you.',
              actionLabel: 'Create goal',
              onAction: () => context.push(GoalFormScreen.routeFor()),
            );
          }
          return ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              if (active.isNotEmpty) ...[
                SectionHeader(
                  title: 'In progress',
                  subtitle: '${active.length} goals',
                ),
                for (final goal in active)
                  _GoalCard(goal: goal, currency: currency),
              ],
              if (completed.isNotEmpty) ...[
                SectionHeader(
                  title: 'Completed',
                  subtitle: '${completed.length} goals',
                ),
                for (final goal in completed)
                  _GoalCard(goal: goal, currency: currency, completed: true),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.currency,
    this.completed = false,
  });

  final GoalModel goal;
  final String currency;
  final bool completed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = ColorUtils.fromHex(goal.color);
    final remaining = goal.targetAmount - goal.currentAmount;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AppCard(
        onTap: () => context.push(GoalDetailScreen.routeFor(goal.id)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CategoryIcon(
                  icon: ColorUtils.iconFromName(goal.icon),
                  color: goal.color,
                  size: 44,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        goal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (goal.deadline != null)
                        Text(
                          'Target: ${Formatters.fullDate(goal.deadline!)}',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
                if (completed)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 14,
                          color: scheme.onPrimaryContainer,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Done',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  Formatters.currency(goal.currentAmount, currency),
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: tint,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'of ${Formatters.currency(goal.targetAmount, currency)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const Spacer(),
                if (!completed)
                  Text(
                    remaining > 0
                        ? '${Formatters.compactCurrency(remaining, currency)} to go'
                        : 'Reached! 🎉',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: remaining > 0
                          ? scheme.onSurfaceVariant
                          : scheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: goal.progress.clamp(0.0, 1.0),
                minHeight: 10,
                backgroundColor: scheme.surfaceContainerHighest,
                color: tint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
