import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'budget_dao.g.dart';

@DriftAccessor(tables: [Budgets])
class BudgetDao extends DatabaseAccessor<AppDatabase> with _$BudgetDaoMixin {
  BudgetDao(super.db);

  Stream<List<Budget>> watchAll() =>
      (select(budgets)..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
          .watch();

  Stream<List<Budget>> watchActive() =>
      (select(budgets)
            ..where((t) => t.isActive.equals(true))
            ..orderBy([
              (t) => OrderingTerm(
                expression: t.createdAt,
                mode: OrderingMode.desc,
              ),
            ]))
          .watch();

  Future<Budget?> getById(String id) =>
      (select(budgets)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(Budget budget) =>
      into(budgets).insertOnConflictUpdate(budget);

  Future<void> setActive(String id, bool active) =>
      (update(budgets)..where((t) => t.id.equals(id))).write(
        BudgetsCompanion(isActive: Value<bool>(active)),
      );

  Future<void> deleteById(String id) =>
      (delete(budgets)..where((t) => t.id.equals(id))).go();
}
