import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'transaction_dao.g.dart';

@DriftAccessor(tables: [Transactions])
class TransactionDao extends DatabaseAccessor<AppDatabase>
    with _$TransactionDaoMixin {
  TransactionDao(super.db);

  Stream<List<Transaction>> watchAll() => (select(
    transactions,
  )..orderBy([(t) => OrderingTerm.desc(t.date)])).watch();

  Stream<List<Transaction>> watchByWallet(String walletId) =>
      (select(transactions)
            ..where((t) => t.walletId.equals(walletId))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Stream<List<Transaction>> watchBetween(DateTime start, DateTime end) =>
      (select(transactions)
            ..where((t) => t.date.isBetweenValues(start, end))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Stream<List<Transaction>> watchRecent(int limit) =>
      (select(transactions)
            ..orderBy([(t) => OrderingTerm.desc(t.date)])
            ..limit(limit))
          .watch();

  Stream<List<Transaction>> watchByCategory(String categoryId) =>
      (select(transactions)
            ..where((t) => t.categoryId.equals(categoryId))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .watch();

  Future<List<Transaction>> fetchBetween(DateTime start, DateTime end) =>
      (select(transactions)
            ..where((t) => t.date.isBetweenValues(start, end))
            ..orderBy([(t) => OrderingTerm.desc(t.date)]))
          .get();

  Future<List<Transaction>> search(String query) {
    final q = query.trim();
    if (q.isEmpty) return Future.value(const <Transaction>[]);
    final like = '%$q%';
    return (select(transactions)
          ..where(
            (t) =>
                t.description.like(like) |
                t.merchant.like(like) |
                t.notes.like(like) |
                t.location.like(like),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(50))
        .get();
  }

  Future<Transaction?> getById(String id) =>
      (select(transactions)..where((t) => t.id.equals(id))).getSingleOrNull();

  Stream<Transaction?> watchById(String id) =>
      (select(transactions)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<void> upsert(Transaction transaction) =>
      into(transactions).insertOnConflictUpdate(transaction);

  Future<void> deleteById(String id) =>
      (delete(transactions)..where((t) => t.id.equals(id))).go();
}
