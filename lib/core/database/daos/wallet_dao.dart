import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'wallet_dao.g.dart';

@DriftAccessor(tables: [Wallets])
class WalletDao extends DatabaseAccessor<AppDatabase> with _$WalletDaoMixin {
  WalletDao(super.db);

  Stream<List<Wallet>> watchAll() => (select(
    wallets,
  )..orderBy([(t) => OrderingTerm(expression: t.createdAt)])).watch();

  Stream<List<Wallet>> watchActive() =>
      (select(wallets)
            ..where((t) => t.isArchived.equals(false))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .watch();

  Stream<Wallet?> watchById(String id) =>
      (select(wallets)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<Wallet?> getById(String id) =>
      (select(wallets)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<List<Wallet>> getActive() =>
      (select(wallets)
            ..where((t) => t.isArchived.equals(false))
            ..orderBy([(t) => OrderingTerm(expression: t.createdAt)]))
          .get();

  Future<void> upsert(Wallet wallet) =>
      into(wallets).insertOnConflictUpdate(wallet);

  Future<void> setBalance(String id, double balance) =>
      (update(wallets)..where((t) => t.id.equals(id))).write(
        WalletsCompanion(balance: Value<double>(balance)),
      );

  Future<void> setArchived(String id, bool archived) =>
      (update(wallets)..where((t) => t.id.equals(id))).write(
        WalletsCompanion(isArchived: Value<bool>(archived)),
      );

  Future<void> deleteById(String id) =>
      (delete(wallets)..where((t) => t.id.equals(id))).go();
}
