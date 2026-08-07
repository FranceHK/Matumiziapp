import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/daos/budget_dao.dart';
import '../database/daos/category_dao.dart';
import '../database/daos/debt_dao.dart';
import '../database/daos/goal_dao.dart';
import '../database/daos/transaction_dao.dart';
import '../database/daos/user_profile_dao.dart';
import '../database/daos/wallet_dao.dart';

/// Single shared [AppDatabase] instance for the app's lifetime.
final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final walletDaoProvider = Provider<WalletDao>(
  (ref) => WalletDao(ref.watch(databaseProvider)),
);

final categoryDaoProvider = Provider<CategoryDao>(
  (ref) => CategoryDao(ref.watch(databaseProvider)),
);

final transactionDaoProvider = Provider<TransactionDao>(
  (ref) => TransactionDao(ref.watch(databaseProvider)),
);

final budgetDaoProvider = Provider<BudgetDao>(
  (ref) => BudgetDao(ref.watch(databaseProvider)),
);

final goalDaoProvider = Provider<GoalDao>(
  (ref) => GoalDao(ref.watch(databaseProvider)),
);

final debtDaoProvider = Provider<DebtDao>(
  (ref) => DebtDao(ref.watch(databaseProvider)),
);

final userProfileDaoProvider = Provider<UserProfileDao>(
  (ref) => UserProfileDao(ref.watch(databaseProvider)),
);
