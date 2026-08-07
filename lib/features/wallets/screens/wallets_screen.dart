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
import '../../../core/widgets/section_header.dart';
import '../models/wallet_model.dart';
import '../providers/wallet_providers.dart';
import 'wallet_form_screen.dart';

class WalletsScreen extends ConsumerWidget {
  const WalletsScreen({super.key});

  static const String routePath = '/wallets';

  Future<void> _openForm(BuildContext context) async {
    await context.push(WalletFormScreen.routeFor());
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final walletsAsync = ref.watch(allWalletsProvider);
    final totalAsync = ref.watch(totalBalanceProvider);
    final currency = ref.watch(settingsProvider).currencyCode;

    return AppPage(
      appBar: AppBar(
        title: const Text('Wallets'),
        actions: [
          IconButton(
            tooltip: 'Add wallet',
            icon: const Icon(Icons.add),
            onPressed: () => _openForm(context),
          ),
        ],
      ),
      child: walletsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (wallets) {
          final active = wallets.where((w) => !w.isArchived).toList();
          final archived = wallets.where((w) => w.isArchived).toList();

          if (wallets.isEmpty) {
            return EmptyState(
              icon: Icons.account_balance_wallet_outlined,
              title: 'No wallets yet',
              subtitle:
                  'Create a wallet for your cash, bank accounts or mobile money.',
              actionLabel: 'Create wallet',
              onAction: () => _openForm(context),
            );
          }

          return ListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.only(top: 8, bottom: 96),
            children: [
              _TotalCard(total: totalAsync.value, currency: currency),
              const SizedBox(height: 24),
              SectionHeader(
                title: 'My wallets',
                subtitle: '${active.length} active',
              ),
              const SizedBox(height: 8),
              for (final wallet in active)
                _WalletCard(wallet: wallet, currency: currency),
              if (archived.isNotEmpty) ...[
                const SizedBox(height: 24),
                SectionHeader(title: 'Archived'),
                const SizedBox(height: 8),
                for (final wallet in archived)
                  _WalletCard(
                    wallet: wallet,
                    currency: currency,
                    archived: true,
                  ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TotalCard extends StatelessWidget {
  const _TotalCard({required this.total, required this.currency});

  final double? total;
  final String currency;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      color: scheme.primary,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total balance',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimary.withValues(alpha: 0.85),
            ),
          ),
          const SizedBox(height: 6),
          total == null
              ? const SizedBox(height: 28)
              : Text(
                  Formatters.signedCurrency(total!, currency, locale: 'en'),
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

class _WalletCard extends ConsumerWidget {
  const _WalletCard({
    required this.wallet,
    required this.currency,
    this.archived = false,
  });

  final WalletModel wallet;
  final String currency;
  final bool archived;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tint = ColorUtils.fromHex(wallet.color);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: AppCard(
        onTap: () => context.push('/wallets/${wallet.id}'),
        child: Row(
          children: [
            CategoryIcon(
              icon: ColorUtils.iconFromName(wallet.icon),
              color: wallet.color,
              size: 46,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          wallet.name,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (archived) ...[
                        const SizedBox(width: 6),
                        Icon(
                          Icons.archive_outlined,
                          size: 15,
                          color: scheme.onSurfaceVariant,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    wallet.typeLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              Formatters.currency(
                wallet.balance,
                wallet.currency,
                locale: 'en',
              ),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: tint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
