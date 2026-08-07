import '../../../core/database/app_database.dart';
import '../../../core/database/daos/transaction_dao.dart';
import '../../../core/database/daos/wallet_dao.dart';
import '../models/transaction_model.dart';

/// Data contract for transactions and their aggregates.
abstract interface class TransactionRepository {
  Stream<List<TransactionModel>> watchAll();
  Stream<List<TransactionModel>> watchByWallet(String walletId);
  Stream<List<TransactionModel>> watchRecent(int limit);
  Stream<List<TransactionModel>> watchByCategory(String categoryId);
  Stream<List<TransactionModel>> watchBetween(DateTime start, DateTime end);

  Future<List<TransactionModel>> fetchBetween(DateTime start, DateTime end);
  Future<List<TransactionModel>> search(String query);
  Future<TransactionModel?> getById(String id);
  Stream<TransactionModel?> watchById(String id);

  /// Creates a transaction and updates the wallet balance.
  Future<TransactionModel> create(TransactionModel transaction);

  /// Updates a transaction, adjusting the wallet balance by the delta.
  Future<void> update(TransactionModel transaction);

  /// Removes a transaction and reverses its effect on the wallet balance.
  Future<void> delete(String id);
}

/// Local SQLite implementation.
///
/// Balance mutation is the repository's business rule: income adds to the
/// wallet, expense subtracts. Editing and deleting recompute the delta so
/// wallets stay consistent.
class LocalTransactionRepository implements TransactionRepository {
  LocalTransactionRepository(this._dao, this._walletDao);

  final TransactionDao _dao;
  final WalletDao _walletDao;

  @override
  Stream<List<TransactionModel>> watchAll() => _dao.watchAll().map(
    (rows) => rows.map(TransactionModel.fromRow).toList(),
  );

  @override
  Stream<List<TransactionModel>> watchByWallet(String walletId) => _dao
      .watchByWallet(walletId)
      .map((rows) => rows.map(TransactionModel.fromRow).toList());

  @override
  Stream<List<TransactionModel>> watchRecent(int limit) => _dao
      .watchRecent(limit)
      .map((rows) => rows.map(TransactionModel.fromRow).toList());

  @override
  Stream<List<TransactionModel>> watchByCategory(String categoryId) => _dao
      .watchByCategory(categoryId)
      .map((rows) => rows.map(TransactionModel.fromRow).toList());

  @override
  Stream<List<TransactionModel>> watchBetween(DateTime start, DateTime end) =>
      _dao
          .watchBetween(start, end)
          .map((rows) => rows.map(TransactionModel.fromRow).toList());

  @override
  Future<List<TransactionModel>> fetchBetween(
    DateTime start,
    DateTime end,
  ) async => (await _dao.fetchBetween(
    start,
    end,
  )).map(TransactionModel.fromRow).toList();

  @override
  Future<List<TransactionModel>> search(String query) async =>
      (await _dao.search(query)).map(TransactionModel.fromRow).toList();

  @override
  Future<TransactionModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : TransactionModel.fromRow(row);
  }

  @override
  Stream<TransactionModel?> watchById(String id) => _dao
      .watchById(id)
      .map((row) => row == null ? null : TransactionModel.fromRow(row));

  @override
  Future<TransactionModel> create(TransactionModel transaction) async {
    final now = DateTime.now();
    final model = transaction.copyWith(
      id: transaction.id.isEmpty
          ? 'txn-${now.microsecondsSinceEpoch}'
          : transaction.id,
      createdAt: now,
      updatedAt: now,
    );
    await _dao.upsert(_toRow(model));
    await _applyBalance(model.walletId, model.type.sign * model.amount);
    return model;
  }

  @override
  Future<void> update(TransactionModel transaction) async {
    final existing = await getById(transaction.id);
    await _dao.upsert(_toRow(transaction.copyWith(updatedAt: DateTime.now())));

    if (existing != null) {
      if (existing.walletId == transaction.walletId) {
        final delta =
            transaction.type.sign * transaction.amount -
            existing.type.sign * existing.amount;
        await _applyBalance(transaction.walletId, delta);
      } else {
        // Wallet changed: reverse old effect, apply new effect.
        await _applyBalance(
          existing.walletId,
          -existing.type.sign * existing.amount,
        );
        await _applyBalance(
          transaction.walletId,
          transaction.type.sign * transaction.amount,
        );
      }
    }
  }

  @override
  Future<void> delete(String id) async {
    final existing = await getById(id);
    if (existing != null) {
      await _applyBalance(
        existing.walletId,
        -existing.type.sign * existing.amount,
      );
    }
    await _dao.deleteById(id);
  }

  Future<void> _applyBalance(String walletId, double delta) async {
    final wallet = await _walletDao.getById(walletId);
    if (wallet == null) return;
    await _walletDao.setBalance(walletId, wallet.balance + delta);
  }

  Transaction _toRow(TransactionModel m) => Transaction(
    id: m.id,
    type: m.type,
    amount: m.amount,
    categoryId: m.categoryId,
    walletId: m.walletId,
    description: m.description,
    merchant: m.merchant,
    date: m.date,
    location: m.location,
    paymentMethod: m.paymentMethod,
    tags: m.tags,
    receiptPath: m.receiptPath,
    recurrence: m.recurrence,
    splitGroupId: m.splitGroupId,
    notes: m.notes,
    createdAt: m.createdAt,
    updatedAt: m.updatedAt,
  );
}
