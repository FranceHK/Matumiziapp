import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/empty_state.dart';
import '../../wallets/models/wallet_model.dart';
import '../../wallets/providers/wallet_providers.dart';
import '../models/transaction_model.dart';
import '../providers/transaction_providers.dart';
import 'transaction_form_screen.dart';

class TransactionDetailScreen extends ConsumerWidget {
  const TransactionDetailScreen({super.key, required this.transactionId});

  static String routeFor(String id) => '/transactions/$id';

  final String transactionId;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete transaction?',
      message: 'The wallet balance will be adjusted accordingly.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(transactionRepositoryProvider).delete(transactionId);
    if (context.mounted) {
      context.pop();
      await AppDialogs.showSnack(context, 'Transaction deleted');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txAsync = ref.watch(transactionByIdProvider(transactionId));

    return txAsync.when(
      loading: () =>
          const AppPage(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => AppPage(
        appBar: AppBar(title: const Text('Transaction')),
        child: Center(child: Text('$e')),
      ),
      data: (tx) {
        if (tx == null) {
          return AppPage(
            appBar: AppBar(title: const Text('Transaction')),
            child: const EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Transaction not found',
            ),
          );
        }
        return _TransactionDetail(
          transaction: tx,
          onEdit: () => context.push(TransactionFormScreen.routeFor(id: tx.id)),
          onDelete: () => _confirmDelete(context, ref),
        );
      },
    );
  }
}

class _TransactionDetail extends ConsumerWidget {
  const _TransactionDetail({
    required this.transaction,
    required this.onEdit,
    required this.onDelete,
  });

  final TransactionModel transaction;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final category = transaction.categoryId == null
        ? null
        : categories.where((c) => c.id == transaction.categoryId).firstOrNull;
    final wallet = ref
        .watch(activeWalletsProvider)
        .value
        ?.where((w) => w.id == transaction.walletId)
        .firstOrNull;

    final tint = category != null
        ? ColorUtils.fromHex(category.color)
        : scheme.primary;

    return AppPage(
      appBar: AppBar(
        title: const Text('Transaction'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: onEdit,
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: onDelete,
          ),
        ],
      ),
      child: ListView(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.only(top: 8, bottom: 32),
        children: [
          AppCard(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                CategoryIcon(
                  icon: ColorUtils.iconFromName(category?.icon ?? 'category'),
                  color: category?.color,
                  size: 64,
                  iconSize: 32,
                ),
                const SizedBox(height: 14),
                Text(
                  transaction.displayTitle,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (transaction.merchant != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    transaction.merchant!,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                Text(
                  Formatters.signedCurrency(
                    transaction.amount,
                    _currencyFor(wallet),
                    locale: 'en',
                  ),
                  style: theme.textTheme.headlineMedium?.copyWith(
                    color: transaction.isIncome ? scheme.primary : scheme.error,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  transaction.isIncome ? 'Income' : 'Expense',
                  style: theme.textTheme.bodySmall?.copyWith(color: tint),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              children: [
                _DetailRow(
                  icon: Icons.category_outlined,
                  label: 'Category',
                  value: category?.name ?? 'Uncategorized',
                ),
                _DetailRow(
                  icon: Icons.account_balance_wallet_outlined,
                  label: 'Wallet',
                  value: wallet?.name ?? '—',
                ),
                _DetailRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Date',
                  value: Formatters.dateTime(transaction.date),
                ),
                _DetailRow(
                  icon: Icons.payment_outlined,
                  label: 'Payment method',
                  value: transaction.paymentMethod?.label ?? '—',
                ),
                if (transaction.recurrence.isRecurring)
                  _DetailRow(
                    icon: Icons.repeat_outlined,
                    label: 'Repeats',
                    value: transaction.recurrence.name,
                  ),
                if (transaction.notes != null && transaction.notes!.isNotEmpty)
                  _DetailRow(
                    icon: Icons.sticky_note_2_outlined,
                    label: 'Notes',
                    value: transaction.notes!,
                  ),
                if (transaction.tags.isNotEmpty)
                  _DetailRow(
                    icon: Icons.sell_outlined,
                    label: 'Tags',
                    value: transaction.tags.join(', '),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _currencyFor(WalletModel? wallet) => wallet?.currency ?? 'USD';
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: scheme.onSurfaceVariant),
          const SizedBox(width: 14),
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
