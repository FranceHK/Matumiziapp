import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../providers/goal_providers.dart';
import 'goal_form_screen.dart';

class GoalDetailScreen extends ConsumerWidget {
  const GoalDetailScreen({super.key, required this.goalId});

  static String routeFor(String id) => '/goals/$id';

  final String goalId;

  Future<void> _addContribution(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<({double amount, bool withdraw})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      builder: (context) => _ContributionSheet(),
    );
    if (result == null) return;
    final sign = result.withdraw ? -1.0 : 1.0;
    await ref
        .read(goalRepositoryProvider)
        .addContribution(goalId, sign * result.amount);
    if (context.mounted) {
      await AppDialogs.showSnack(
        context,
        result.withdraw ? 'Withdrawn' : 'Contribution added',
      );
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete goal?',
      message: 'This removes the goal and its progress.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(goalRepositoryProvider).delete(goalId);
    if (context.mounted) {
      context.pop();
      await AppDialogs.showSnack(context, 'Goal deleted');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalAsync = ref.watch(goalProvider(goalId));
    final currency = ref.watch(settingsProvider).currencyCode;

    return goalAsync.when(
      loading: () =>
          const AppPage(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => AppPage(
        appBar: AppBar(title: const Text('Goal')),
        child: Center(child: Text('$e')),
      ),
      data: (goal) {
        if (goal == null) {
          return AppPage(
            appBar: AppBar(title: const Text('Goal')),
            child: const EmptyState(
              icon: Icons.flag_outlined,
              title: 'Goal not found',
            ),
          );
        }
        final remaining = goal.targetAmount - goal.currentAmount;
        return AppPage(
          appBar: AppBar(
            title: Text(goal.name),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    context.push(GoalFormScreen.routeFor(id: goal.id)),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          floatingActionButton: goal.isCompleted
              ? null
              : NeumorphicButton.extended(
                  onPressed: () => _addContribution(context, ref),
                  icon: const Icon(Icons.add),
                  label: const Text('Contribute'),
                ),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              AppCard(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    CategoryIcon(
                      icon: ColorUtils.iconFromName(goal.icon),
                      color: goal.color,
                      size: 64,
                      iconSize: 32,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      goal.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (goal.deadline != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Target: ${Formatters.fullDate(goal.deadline!)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                    const SizedBox(height: 20),
                    Text(
                      Formatters.currency(goal.currentAmount, currency),
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: ColorUtils.fromHex(goal.color),
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'of ${Formatters.currency(goal.targetAmount, currency)}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 18),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: goal.progress.clamp(0.0, 1.0),
                        minHeight: 12,
                        color: ColorUtils.fromHex(goal.color),
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceContainerHighest,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      goal.isCompleted
                          ? 'Goal reached — congratulations! 🎉'
                          : '${Formatters.compactCurrency(remaining, currency)} to go',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: goal.isCompleted
                            ? Theme.of(context).colorScheme.primary
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (goal.notes != null && goal.notes!.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      Text(
                        goal.notes!,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ContributionSheet extends StatefulWidget {
  @override
  State<_ContributionSheet> createState() => _ContributionSheetState();
}

class _ContributionSheetState extends State<_ContributionSheet> {
  final _controller = TextEditingController();
  bool _withdraw = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_controller.text) ?? 0;
    if (amount <= 0) return;
    Navigator.pop(context, (amount: amount, withdraw: _withdraw));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _withdraw ? 'Withdraw from goal' : 'Add to goal',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                label: Text('Add'),
                icon: Icon(Icons.add),
              ),
              ButtonSegment(
                value: true,
                label: Text('Withdraw'),
                icon: Icon(Icons.remove),
              ),
            ],
            selected: {_withdraw},
            onSelectionChanged: (s) => setState(() => _withdraw = s.first),
          ),
          const SizedBox(height: 16),
          AmountField(controller: _controller, currencyCode: 'USD'),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: Text(_withdraw ? 'Withdraw' : 'Add'),
            ),
          ),
        ],
      ),
    );
  }
}
