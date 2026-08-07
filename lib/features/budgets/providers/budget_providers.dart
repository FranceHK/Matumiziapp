import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/enums.dart';
import '../../../core/providers/database_provider.dart';
import '../../transactions/providers/transaction_providers.dart';
import '../models/budget_model.dart';
import '../repositories/budget_repository.dart';

final budgetRepositoryProvider = Provider<BudgetRepository>(
  (ref) => LocalBudgetRepository(ref.watch(budgetDaoProvider)),
);

final budgetsProvider = StreamProvider<List<BudgetModel>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchActive(),
);

final allBudgetsProvider = StreamProvider<List<BudgetModel>>(
  (ref) => ref.watch(budgetRepositoryProvider).watchAll(),
);

final budgetByIdProvider = FutureProvider.family<BudgetModel?, String>(
  (ref, id) => ref.watch(budgetRepositoryProvider).getById(id),
);

/// Combined budget usage: a [BudgetStatus] per active budget, computed
/// against expense transactions in the budget's window.
final budgetStatusesProvider = StreamProvider<List<BudgetStatus>>((ref) async* {
  final budgets = await ref.watch(budgetsProvider.future);
  final statuses = <BudgetStatus>[];
  for (final budget in budgets) {
    final window = budget.window;
    final transactions = await ref.watch(
      transactionsBetweenProvider(window).future,
    );
    var spent = 0.0;
    for (final t in transactions) {
      if (t.isIncome) continue;
      if (budget.categoryId != null && t.categoryId != budget.categoryId) {
        continue;
      }
      spent += t.amount;
    }
    statuses.add(BudgetStatus(budget: budget, spent: spent));
  }
  yield statuses;
});

/// One budget + its current spent amount.
class BudgetStatus {
  const BudgetStatus({required this.budget, required this.spent});

  final BudgetModel budget;
  final double spent;

  double get remaining => budget.amount - spent;

  double get progress =>
      budget.amount <= 0 ? 0 : (spent / budget.amount).clamp(0.0, 1.0);

  bool get isOverspent => spent > budget.amount;

  double get percentUsed =>
      budget.amount <= 0 ? 0 : spent / budget.amount * 100;
}

extension BudgetWindow on BudgetModel {
  /// Inclusive date window the budget applies to.
  ({DateTime start, DateTime end}) get window {
    final start = startDate;
    final end = switch (period) {
      BudgetPeriod.weekly => DateTime(
        start.year,
        start.month,
        start.day + 6,
        23,
        59,
        59,
      ),
      BudgetPeriod.monthly => DateTime(
        start.year,
        start.month + 1,
        0,
        23,
        59,
        59,
      ),
      BudgetPeriod.yearly => DateTime(start.year, 12, 31, 23, 59, 59),
    };
    return (start: start, end: endDate ?? end);
  }
}
