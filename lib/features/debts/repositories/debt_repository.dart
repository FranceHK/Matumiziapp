import '../../../core/database/app_database.dart';
import '../../../core/database/daos/debt_dao.dart';
import '../../../core/models/enums.dart';
import '../models/debt_model.dart';
import '../models/debt_payment_model.dart';

/// Data contract for debts and their payments.
abstract interface class DebtRepository {
  Stream<List<DebtModel>> watchAll();
  Future<DebtModel?> getById(String id);
  Stream<DebtModel?> watchById(String id);

  Future<DebtModel> create({
    required String title,
    required DebtDirection direction,
    required double totalAmount,
    double paidAmount,
    DateTime? dueDate,
    DateTime? reminderDate,
    String? notes,
  });

  Future<void> update(DebtModel debt);
  Future<void> delete(String id);
  Future<void> setSettled(String id, bool settled);

  /// Records a payment and recomputes paid/total + settled status.
  Future<void> recordPayment({
    required String debtId,
    required double amount,
    required DateTime date,
    String? notes,
  });

  Stream<List<DebtPaymentModel>> watchPayments(String debtId);
  Future<List<DebtPaymentModel>> getPayments(String debtId);
  Future<void> deletePayment(String paymentId);
}

/// Local SQLite implementation.
class LocalDebtRepository implements DebtRepository {
  LocalDebtRepository(this._dao);

  final DebtDao _dao;

  @override
  Stream<List<DebtModel>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(DebtModel.fromRow).toList());

  @override
  Future<DebtModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : DebtModel.fromRow(row);
  }

  @override
  Stream<DebtModel?> watchById(String id) => _dao
      .watchById(id)
      .map((row) => row == null ? null : DebtModel.fromRow(row));

  @override
  Future<DebtModel> create({
    required String title,
    required DebtDirection direction,
    required double totalAmount,
    double paidAmount = 0,
    DateTime? dueDate,
    DateTime? reminderDate,
    String? notes,
  }) async {
    final model = DebtModel(
      id: 'debt-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      direction: direction,
      totalAmount: totalAmount,
      paidAmount: paidAmount,
      dueDate: dueDate,
      reminderDate: reminderDate,
      notes: notes,
      isSettled: paidAmount >= totalAmount,
      createdAt: DateTime.now(),
    );
    await _dao.upsert(_toRow(model));
    return model;
  }

  @override
  Future<void> update(DebtModel debt) => _dao.upsert(_toRow(debt));

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  @override
  Future<void> setSettled(String id, bool settled) =>
      _dao.setSettled(id, settled);

  @override
  Future<void> recordPayment({
    required String debtId,
    required double amount,
    required DateTime date,
    String? notes,
  }) async {
    await _dao.addPayment(
      DebtPayment(
        id: 'pay-${DateTime.now().microsecondsSinceEpoch}',
        debtId: debtId,
        amount: amount,
        date: date,
        notes: notes,
      ),
    );
    await _dao.recomputeFromPayments(debtId);
  }

  @override
  Stream<List<DebtPaymentModel>> watchPayments(String debtId) => _dao
      .watchPayments(debtId)
      .map((rows) => rows.map(DebtPaymentModel.fromRow).toList());

  @override
  Future<List<DebtPaymentModel>> getPayments(String debtId) async =>
      (await _dao.getPayments(debtId)).map(DebtPaymentModel.fromRow).toList();

  @override
  Future<void> deletePayment(String paymentId) async {
    final payment = await _dao.getPaymentById(paymentId);
    await _dao.deletePayment(paymentId);
    if (payment != null) await _dao.recomputeFromPayments(payment.debtId);
  }

  Debt _toRow(DebtModel m) => Debt(
    id: m.id,
    title: m.title,
    direction: m.direction,
    totalAmount: m.totalAmount,
    paidAmount: m.paidAmount,
    dueDate: m.dueDate,
    reminderDate: m.reminderDate,
    notes: m.notes,
    isSettled: m.isSettled,
    createdAt: m.createdAt,
  );
}
