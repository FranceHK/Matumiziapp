import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/database_provider.dart';
import '../../../core/providers/settings_provider.dart';
import '../models/wallet_model.dart';
import '../repositories/wallet_repository.dart';

final walletRepositoryProvider = Provider<WalletRepository>(
  (ref) => LocalWalletRepository(ref.watch(walletDaoProvider)),
);

/// Active (non-archived) wallets, ordered by creation.
final activeWalletsProvider = StreamProvider<List<WalletModel>>(
  (ref) => ref.watch(walletRepositoryProvider).watchActive(),
);

/// All wallets including archived ones.
final allWalletsProvider = StreamProvider<List<WalletModel>>(
  (ref) => ref.watch(walletRepositoryProvider).watchAll(),
);

final walletByIdProvider = StreamProvider.family<WalletModel?, String>(
  (ref, id) => ref.watch(walletRepositoryProvider).watchById(id),
);

/// Sum of active wallet balances.
final totalBalanceProvider = FutureProvider<double>((ref) async {
  final wallets = await ref.watch(activeWalletsProvider.future);
  return wallets.fold<double>(0, (sum, w) => sum + w.balance);
});

/// Resolves the default wallet for new transactions (settings default, else
/// the first active wallet).
final defaultWalletProvider = FutureProvider<WalletModel?>((ref) async {
  final settings = ref.watch(settingsProvider);
  final wallets = await ref.watch(activeWalletsProvider.future);
  if (wallets.isEmpty) return null;
  final preferred = settings.defaultWalletId;
  if (preferred != null) {
    final match = wallets.where((w) => w.id == preferred).firstOrNull;
    if (match != null) return match;
  }
  return wallets.first;
});
