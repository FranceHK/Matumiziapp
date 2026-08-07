import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'goal_dao.g.dart';

@DriftAccessor(tables: [Goals])
class GoalDao extends DatabaseAccessor<AppDatabase> with _$GoalDaoMixin {
  GoalDao(super.db);

  Stream<List<Goal>> watchAll() =>
      (select(goals)..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
          .watch();

  Future<Goal?> getById(String id) =>
      (select(goals)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Goal?> watchById(String id) =>
      (select(goals)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<void> upsert(Goal goal) => into(goals).insertOnConflictUpdate(goal);

  Future<void> setCurrentAmount(String id, double amount) =>
      (update(goals)..where((t) => t.id.equals(id))).write(
        GoalsCompanion(currentAmount: Value<double>(amount)),
      );

  Future<void> setCompleted(String id, bool completed) =>
      (update(goals)..where((t) => t.id.equals(id))).write(
        GoalsCompanion(isCompleted: Value<bool>(completed)),
      );

  Future<void> deleteById(String id) =>
      (delete(goals)..where((t) => t.id.equals(id))).go();
}
