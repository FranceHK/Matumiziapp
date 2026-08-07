import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/models/enums.dart';
import '../../../core/models/summary.dart';
import '../../../core/providers/database_provider.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';

// ---------------------------------------------------------------------------
// Repositories
// ---------------------------------------------------------------------------

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => LocalCategoryRepository(ref.watch(categoryDaoProvider)),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => LocalTransactionRepository(
    ref.watch(transactionDaoProvider),
    ref.watch(walletDaoProvider),
  ),
);

// ---------------------------------------------------------------------------
// Categories
// ---------------------------------------------------------------------------

final categoriesProvider = StreamProvider<List<CategoryModel>>(
  (ref) => ref.watch(categoryRepositoryProvider).watchAll(),
);

final expenseCategoriesProvider = StreamProvider<List<CategoryModel>>(
  (ref) =>
      ref.watch(categoryRepositoryProvider).watchByType(CategoryType.expense),
);

final incomeCategoriesProvider = StreamProvider<List<CategoryModel>>(
  (ref) =>
      ref.watch(categoryRepositoryProvider).watchByType(CategoryType.income),
);

final categoryByIdProvider = FutureProvider.family<CategoryModel?, String>(
  (ref, id) => ref.watch(categoryRepositoryProvider).getById(id),
);

// ---------------------------------------------------------------------------
// Transactions
// ---------------------------------------------------------------------------

final transactionsProvider = StreamProvider<List<TransactionModel>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAll(),
);

/// All-time income/expense totals, for the Account screen stats row.
final lifetimeSummaryProvider = Provider<PeriodSummary>((ref) {
  final transactions = ref.watch(transactionsProvider).value;
  if (transactions == null) return const PeriodSummary(income: 0, expense: 0);
  double income = 0;
  double expense = 0;
  for (final t in transactions) {
    if (t.isIncome) {
      income += t.amount;
    } else {
      expense += t.amount;
    }
  }
  return PeriodSummary(income: income, expense: expense);
});

final recentTransactionsProvider = StreamProvider<List<TransactionModel>>(
  (ref) => ref
      .watch(transactionRepositoryProvider)
      .watchRecent(AppConstants.recentTransactionsLimit),
);

final transactionByIdProvider =
    StreamProvider.family<TransactionModel?, String>(
      (ref, id) => ref.watch(transactionRepositoryProvider).watchById(id),
    );

final transactionsByWalletProvider =
    StreamProvider.family<List<TransactionModel>, String>(
      (ref, walletId) =>
          ref.watch(transactionRepositoryProvider).watchByWallet(walletId),
    );

final transactionsBetweenProvider = StreamProvider.autoDispose
    .family<List<TransactionModel>, ({DateTime start, DateTime end})>(
      (ref, range) => ref
          .watch(transactionRepositoryProvider)
          .watchBetween(range.start, range.end),
    );

// ---------------------------------------------------------------------------
// Derived summaries
// ---------------------------------------------------------------------------

/// Combines the transactions in [range] into a [PeriodSummary].
final periodSummaryProvider =
    FutureProvider.family<PeriodSummary, ({DateTime start, DateTime end})>((
      ref,
      range,
    ) async {
      final transactions = await ref.watch(
        transactionsBetweenProvider(range).future,
      );
      double income = 0;
      double expense = 0;
      for (final t in transactions) {
        if (t.isIncome) {
          income += t.amount;
        } else {
          expense += t.amount;
        }
      }
      return PeriodSummary(income: income, expense: expense);
    });

/// Expense/income totals grouped by category in [range].
final categoryBreakdownProvider =
    FutureProvider.family<
      List<CategoryTotal>,
      ({DateTime start, DateTime end})
    >((ref, range) async {
      final transactions = await ref.watch(
        transactionsBetweenProvider(range).future,
      );
      final categories = await ref.watch(categoriesProvider.future);
      final byId = {for (final c in categories) c.id: c};

      final totals = <String, CategoryTotal>{};
      for (final t in transactions) {
        final cat = t.categoryId == null ? null : byId[t.categoryId];
        final key = cat?.id ?? 'uncategorized';
        final existing = totals[key];
        final color = cat?.color ?? '#94A3B8';
        final icon = cat?.icon ?? 'category';
        final name = cat?.name ?? 'Uncategorized';
        final amount = t.isIncome ? t.amount : -t.amount;
        totals[key] = CategoryTotal(
          categoryId: key,
          name: name,
          icon: icon,
          color: color,
          amount: (existing?.amount ?? 0) + amount,
        );
      }
      final result = totals.values.toList()
        ..sort((a, b) => b.amount.abs().compareTo(a.amount.abs()));
      return result;
    });

/// Converts a [List<TransactionModel>] into monthly series points
/// (used by the dashboard spend chart).
List<SeriesPoint> monthlySeries(
  List<TransactionModel> transactions, {
  required int months,
}) {
  final now = DateTime.now();
  final points = <SeriesPoint>[];
  final first = DateTime(now.year, now.month - (months - 1), 1);

  for (var i = 0; i < months; i++) {
    final month = DateTime(first.year, first.month + i, 1);
    final next = DateTime(month.year, month.month + 1, 1);
    double expense = 0;
    for (final t in transactions) {
      if (!t.date.isBefore(month) && t.date.isBefore(next)) {
        if (!t.isIncome) {
          expense += t.amount;
        }
      }
    }
    points.add(SeriesPoint(label: _monthLabel(month), value: expense));
  }
  return points;
}

String _monthLabel(DateTime month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return months[month.month - 1];
}
