import '../../../core/database/app_database.dart';
import '../../../core/database/daos/goal_dao.dart';
import '../models/goal_model.dart';

/// Data contract for savings goals.
abstract interface class GoalRepository {
  Stream<List<GoalModel>> watchAll();
  Future<GoalModel?> getById(String id);
  Stream<GoalModel?> watchById(String id);

  Future<GoalModel> create({
    required String name,
    required double targetAmount,
    double currentAmount,
    DateTime? deadline,
    String icon,
    String color,
    String? notes,
  });

  Future<void> update(GoalModel goal);

  /// Adds a contribution to a goal (amount > 0) or withdraws (amount < 0).
  Future<void> addContribution(String id, double amount);

  Future<void> setCompleted(String id, bool completed);
  Future<void> delete(String id);
}

/// Local SQLite implementation.
class LocalGoalRepository implements GoalRepository {
  LocalGoalRepository(this._dao);

  final GoalDao _dao;

  @override
  Stream<List<GoalModel>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(GoalModel.fromRow).toList());

  @override
  Future<GoalModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : GoalModel.fromRow(row);
  }

  @override
  Stream<GoalModel?> watchById(String id) => _dao
      .watchById(id)
      .map((row) => row == null ? null : GoalModel.fromRow(row));

  @override
  Future<GoalModel> create({
    required String name,
    required double targetAmount,
    double currentAmount = 0,
    DateTime? deadline,
    String icon = 'flag',
    String color = '#2E7D32',
    String? notes,
  }) async {
    final model = GoalModel(
      id: 'goal-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      deadline: deadline,
      icon: icon,
      color: color,
      notes: notes,
      createdAt: DateTime.now(),
    );
    await _dao.upsert(_toRow(model));
    return model;
  }

  @override
  Future<void> update(GoalModel goal) => _dao.upsert(_toRow(goal));

  @override
  Future<void> addContribution(String id, double amount) async {
    final goal = await _dao.getById(id);
    if (goal == null) return;
    final next = (goal.currentAmount + amount).clamp(0.0, double.infinity);
    await _dao.setCurrentAmount(id, next);
    await _dao.setCompleted(id, next >= goal.targetAmount);
  }

  @override
  Future<void> setCompleted(String id, bool completed) =>
      _dao.setCompleted(id, completed);

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  Goal _toRow(GoalModel m) => Goal(
    id: m.id,
    name: m.name,
    targetAmount: m.targetAmount,
    currentAmount: m.currentAmount,
    deadline: m.deadline,
    icon: m.icon,
    color: m.color,
    notes: m.notes,
    isCompleted: m.isCompleted,
    createdAt: m.createdAt,
  );
}
