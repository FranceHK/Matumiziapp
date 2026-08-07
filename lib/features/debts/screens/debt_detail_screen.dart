import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/amount_field.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';
import '../providers/debt_providers.dart';
import 'debt_form_screen.dart';

class DebtDetailScreen extends ConsumerWidget {
  const DebtDetailScreen({super.key, required this.debtId});

  static String routeFor(String id) => '/debts/$id';

  final String debtId;

  Future<void> _recordPayment(BuildContext context, WidgetRef ref) async {
    final result = await showModalBottomSheet<({double amount, DateTime date})>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
      builder: (context) => _PaymentSheet(debtId: debtId),
    );
    if (result == null) return;
    await ref
        .read(debtRepositoryProvider)
        .recordPayment(
          debtId: debtId,
          amount: result.amount,
          date: result.date,
        );
    if (context.mounted) {
      await AppDialogs.showSnack(context, 'Payment recorded');
    }
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete debt?',
      message: 'This removes the debt and its payment history.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(debtRepositoryProvider).delete(debtId);
    if (context.mounted) {
      context.pop();
      await AppDialogs.showSnack(context, 'Debt deleted');
    }
  }

  Future<void> _markSettled(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Mark as settled?',
      message: 'This flags the debt as fully paid.',
      confirmLabel: 'Settle',
    );
    if (confirmed != true) return;
    await ref.read(debtRepositoryProvider).setSettled(debtId, true);
    if (context.mounted) {
      await AppDialogs.showSnack(context, 'Debt settled');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final debtAsync = ref.watch(debtProvider(debtId));
    final currency = ref.watch(settingsProvider).currencyCode;

    return debtAsync.when(
      loading: () =>
          const AppPage(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => AppPage(
        appBar: AppBar(title: const Text('Debt')),
        child: Center(child: Text('$e')),
      ),
      data: (debt) {
        if (debt == null) {
          return AppPage(
            appBar: AppBar(title: const Text('Debt')),
            child: const EmptyState(
              icon: Icons.swap_horiz_rounded,
              title: 'Debt not found',
            ),
          );
        }
        return AppPage(
          appBar: AppBar(
            title: Text(debt.title),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    context.push(DebtFormScreen.routeFor(id: debt.id)),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          floatingActionButton: debt.isSettled
              ? null
              : NeumorphicButton.extended(
                  onPressed: () => _recordPayment(context, ref),
                  icon: const Icon(Icons.payments_outlined),
                  label: const Text('Payment'),
                ),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              _DebtStatusCard(debt: debt, currency: currency),
              if (!debt.isSettled)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () => _markSettled(context, ref),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text('Mark as settled'),
                  ),
                ),
              const SizedBox(height: 16),
              _PaymentHistory(debtId: debtId, currency: currency),
            ],
          ),
        );
      },
    );
  }
}

class _DebtStatusCard extends StatelessWidget {
  const _DebtStatusCard({required this.debt, required this.currency});

  final DebtModel debt;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isBorrowed = debt.direction == DebtDirection.borrowed;
    final color = debt.isSettled
        ? scheme.onSurfaceVariant
        : (isBorrowed ? scheme.error : scheme.primary);

    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isBorrowed ? 'You owe' : 'Owed to you',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.currency(debt.remaining, currency),
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'of ${Formatters.currency(debt.totalAmount, currency)} total',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: debt.progress.clamp(0.0, 1.0),
              minHeight: 12,
              backgroundColor: scheme.surfaceContainerHighest,
              color: color,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              if (debt.dueDate != null)
                Text(
                  debt.isOverdue
                      ? 'Overdue since ${Formatters.shortDate(debt.dueDate!)}'
                      : 'Due ${Formatters.fullDate(debt.dueDate!)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: debt.isOverdue
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                    fontWeight: debt.isOverdue
                        ? FontWeight.w700
                        : FontWeight.w400,
                  ),
                ),
              const Spacer(),
              Text(
                '${debt.progress * 100 >= 99.5 ? 100 : (debt.progress * 100).toStringAsFixed(0)}% paid',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (debt.notes != null && debt.notes!.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(debt.notes!, style: theme.textTheme.bodySmall),
          ],
        ],
      ),
    );
  }
}

class _PaymentHistory extends ConsumerWidget {
  const _PaymentHistory({required this.debtId, required this.currency});

  final String debtId;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final paymentsAsync = ref.watch(debtPaymentsProvider(debtId));
    final theme = Theme.of(context);

    return paymentsAsync.when(
      loading: () => const Center(
        child: Padding(
          padding: EdgeInsets.all(16),
          child: CircularProgressIndicator(),
        ),
      ),
      error: (e, _) => Center(child: Text('$e')),
      data: (payments) {
        if (payments.isEmpty) {
          return const EmptyState(
            icon: Icons.payments_outlined,
            title: 'No payments yet',
            subtitle: 'Record a payment to track your progress.',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Payment history',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            AppCard(
              child: Column(
                children: [
                  for (final payment in payments)
                    _PaymentRow(payment: payment, currency: currency),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PaymentRow extends StatelessWidget {
  const _PaymentRow({required this.payment, required this.currency});

  final DebtPaymentModel payment;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, size: 22, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  Formatters.fullDate(payment.date),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (payment.notes != null)
                  Text(
                    payment.notes!,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          Text(
            Formatters.currency(payment.amount, currency),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: scheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({required this.debtId});

  final String debtId;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  final _controller = TextEditingController();
  DateTime _date = DateTime.now();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _submit() {
    final amount = double.tryParse(_controller.text) ?? 0;
    if (amount <= 0) return;
    Navigator.pop(context, (amount: amount, date: _date));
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
            'Record payment',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          AmountField(controller: _controller, currencyCode: 'USD'),
          const SizedBox(height: 16),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today_outlined),
            title: Text(Formatters.fullDate(_date)),
            onTap: _pickDate,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _submit,
              child: const Text('Save payment'),
            ),
          ),
        ],
      ),
    );
  }
}
