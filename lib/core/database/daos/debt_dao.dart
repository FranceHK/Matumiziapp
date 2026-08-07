import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'debt_dao.g.dart';

@DriftAccessor(tables: [Debts, DebtPayments])
class DebtDao extends DatabaseAccessor<AppDatabase> with _$DebtDaoMixin {
  DebtDao(super.db);

  Stream<List<Debt>> watchAll() =>
      (select(debts)..orderBy([
            (t) =>
                OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
          .watch();

  Future<Debt?> getById(String id) =>
      (select(debts)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Debt?> watchById(String id) =>
      (select(debts)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<void> upsert(Debt debt) => into(debts).insertOnConflictUpdate(debt);

  Future<void> settle(String id, {required double totalPaid}) =>
      (update(debts)..where((t) => t.id.equals(id))).write(
        DebtsCompanion(
          paidAmount: Value<double>(totalPaid),
          isSettled: const Value<bool>(true),
        ),
      );

  Future<void> setSettled(String id, bool settled) =>
      (update(debts)..where((t) => t.id.equals(id))).write(
        DebtsCompanion(isSettled: Value<bool>(settled)),
      );

  Future<void> deleteById(String id) async {
    await (delete(debtPayments)..where((t) => t.debtId.equals(id))).go();
    await (delete(debts)..where((t) => t.id.equals(id))).go();
  }

  // --- Payments -----------------------------------------------------------

  Stream<List<DebtPayment>> watchPayments(String debtId) =>
      (select(debtPayments)
            ..where((t) => t.debtId.equals(debtId))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<DebtPayment>> getPayments(String debtId) =>
      (select(debtPayments)
            ..where((t) => t.debtId.equals(debtId))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Future<DebtPayment?> getPaymentById(String paymentId) => (select(
    debtPayments,
  )..where((t) => t.id.equals(paymentId))).getSingleOrNull();

  Future<void> addPayment(DebtPayment payment) =>
      into(debtPayments).insertOnConflictUpdate(payment);

  Future<void> deletePayment(String paymentId) =>
      (delete(debtPayments)..where((t) => t.id.equals(paymentId))).go();

  /// Recomputes paidAmount + isSettled for [debtId] from its payments.
  Future<void> recomputeFromPayments(String debtId) async {
    final payments = await getPayments(debtId);
    final totalPaid = payments.fold<double>(0, (sum, p) => sum + p.amount);
    final debt = await getById(debtId);
    if (debt == null) return;
    final settled = totalPaid >= debt.totalAmount;
    await (update(debts)..where((t) => t.id.equals(debtId))).write(
      DebtsCompanion(
        paidAmount: Value<double>(totalPaid),
        isSettled: Value<bool>(settled),
      ),
    );
  }
}
