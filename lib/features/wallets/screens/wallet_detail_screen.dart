import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/utils/color_utils.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/category_icon.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/transaction_tile.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../../transactions/screens/transaction_detail_screen.dart';
import '../../transactions/screens/transaction_form_screen.dart';
import '../models/wallet_model.dart';
import '../providers/wallet_providers.dart';
import 'wallet_form_screen.dart';

class WalletDetailScreen extends ConsumerWidget {
  const WalletDetailScreen({super.key, required this.walletId});

  static String routePath(String id) => '/wallets/$id';

  final String walletId;

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Delete wallet?',
      message: 'This removes the wallet and its transactions permanently.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(walletRepositoryProvider).delete(walletId);
    if (context.mounted) {
      context.pop();
      await AppDialogs.showSnack(context, 'Wallet deleted');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletAsync = ref.watch(walletByIdProvider(walletId));
    final transactionsAsync = ref.watch(transactionsByWalletProvider(walletId));
    final categoriesAsync = ref.watch(categoriesProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return walletAsync.when(
      loading: () =>
          const AppPage(child: Center(child: CircularProgressIndicator())),
      error: (e, _) => AppPage(
        appBar: AppBar(title: const Text('Wallet')),
        child: Center(child: Text('$e')),
      ),
      data: (wallet) {
        if (wallet == null) {
          return AppPage(
            appBar: AppBar(title: const Text('Wallet')),
            child: const EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Wallet not found',
            ),
          );
        }
        return AppPage(
          appBar: AppBar(
            title: Text(wallet.name),
            actions: [
              IconButton(
                tooltip: 'Edit',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () =>
                    context.push(WalletFormScreen.routeFor(id: wallet.id)),
              ),
              IconButton(
                tooltip: 'Delete',
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
          floatingActionButton: NeumorphicButton.extended(
            onPressed: () => context.push(
              TransactionFormScreen.routeFor(walletId: wallet.id),
            ),
            icon: const Icon(Icons.add),
            label: const Text('Add'),
          ),
          child: ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              _BalanceHeader(wallet: wallet),
              const SizedBox(height: 24),
              SectionHeader(title: 'Transactions'),
              const SizedBox(height: 8),
              transactionsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (e, _) => Center(child: Text('$e')),
                data: (transactions) {
                  if (transactions.isEmpty) {
                    return const EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions',
                      subtitle: 'Tap "Add" to record income or spending here.',
                    );
                  }
                  final categories = categoriesAsync.value ?? const [];
                  final byId = {for (final c in categories) c.id: c};
                  return Column(
                    children: [
                      for (final t in transactions)
                        _buildTile(context, t, byId, currency),
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTile(
    BuildContext context,
    TransactionModel t,
    Map<String, CategoryModel> byId,
    String currency,
  ) {
    final cat = byId[t.categoryId];
    return TransactionTile(
      icon: cat?.icon ?? 'category',
      title: t.displayTitle,
      subtitle: cat?.name ?? 'Uncategorized',
      amount: t.amount,
      currencyCode: currency,
      isIncome: t.isIncome,
      showDivider: true,
      onTap: () => context.push(TransactionDetailScreen.routeFor(t.id)),
    );
  }
}

class _BalanceHeader extends StatelessWidget {
  const _BalanceHeader({required this.wallet});

  final WalletModel wallet;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = ColorUtils.fromHex(wallet.color);
    return AppCard(
      color: scheme.primary,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CategoryIcon(
                icon: ColorUtils.iconFromName(wallet.icon),
                color: wallet.color,
                backgroundColor: scheme.onPrimary.withValues(alpha: 0.18),
                size: 44,
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    wallet.name,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: scheme.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    wallet.typeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onPrimary.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.public, size: 14, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      wallet.currency,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Available balance',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            Formatters.currency(wallet.balance, wallet.currency, locale: 'en'),
            style: theme.textTheme.headlineMedium?.copyWith(
              color: scheme.onPrimary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
