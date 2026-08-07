import '../../../core/database/app_database.dart';
import '../../../core/database/daos/budget_dao.dart';
import '../../../core/models/enums.dart';
import '../models/budget_model.dart';

/// Data contract for budgets.
abstract interface class BudgetRepository {
  Stream<List<BudgetModel>> watchAll();
  Stream<List<BudgetModel>> watchActive();
  Future<BudgetModel?> getById(String id);

  Future<BudgetModel> create({
    required String name,
    String? categoryId,
    required double amount,
    required BudgetPeriod period,
    required DateTime startDate,
  });

  Future<void> update(BudgetModel budget);
  Future<void> setActive(String id, bool active);
  Future<void> delete(String id);
}

/// Local SQLite implementation.
class LocalBudgetRepository implements BudgetRepository {
  LocalBudgetRepository(this._dao);

  final BudgetDao _dao;

  @override
  Stream<List<BudgetModel>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(BudgetModel.fromRow).toList());

  @override
  Stream<List<BudgetModel>> watchActive() =>
      _dao.watchActive().map((rows) => rows.map(BudgetModel.fromRow).toList());

  @override
  Future<BudgetModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : BudgetModel.fromRow(row);
  }

  @override
  Future<BudgetModel> create({
    required String name,
    String? categoryId,
    required double amount,
    required BudgetPeriod period,
    required DateTime startDate,
  }) async {
    final model = BudgetModel(
      id: 'budget-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      categoryId: categoryId,
      amount: amount,
      period: period,
      startDate: startDate,
      endDate: _endDateFor(period, startDate),
      createdAt: DateTime.now(),
    );
    await _dao.upsert(_toRow(model));
    return model;
  }

  @override
  Future<void> update(BudgetModel budget) => _dao.upsert(_toRow(budget));

  @override
  Future<void> setActive(String id, bool active) => _dao.setActive(id, active);

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  DateTime? _endDateFor(BudgetPeriod period, DateTime start) {
    switch (period) {
      case BudgetPeriod.weekly:
        return DateTime(start.year, start.month, start.day + 6, 23, 59, 59);
      case BudgetPeriod.monthly:
        return DateTime(start.year, start.month + 1, 0, 23, 59, 59);
      case BudgetPeriod.yearly:
        return DateTime(start.year, 12, 31, 23, 59, 59);
    }
  }

  Budget _toRow(BudgetModel m) => Budget(
    id: m.id,
    name: m.name,
    categoryId: m.categoryId,
    amount: m.amount,
    period: m.period,
    startDate: m.startDate,
    endDate: m.endDate,
    isActive: m.isActive,
    createdAt: m.createdAt,
  );
}
