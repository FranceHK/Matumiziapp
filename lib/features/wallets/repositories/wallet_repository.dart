import '../../../core/database/app_database.dart';
import '../../../core/database/daos/wallet_dao.dart';
import '../../../core/models/enums.dart';
import '../models/wallet_model.dart';

/// Data contract for wallet storage.
///
/// Implemented locally today; a remote implementation can be swapped in for
/// cloud sync without touching presentation code.
abstract interface class WalletRepository {
  Stream<List<WalletModel>> watchAll();
  Stream<List<WalletModel>> watchActive();
  Stream<WalletModel?> watchById(String id);

  Future<WalletModel?> getById(String id);
  Future<List<WalletModel>> getActive();
  Future<List<WalletModel>> getAll();

  Future<WalletModel> create({
    required String name,
    required WalletType type,
    required String currency,
    required String color,
    required String icon,
    required double initialBalance,
  });

  Future<void> update(WalletModel wallet);
  Future<void> setBalance(String id, double balance);
  Future<void> setArchived(String id, bool archived);
  Future<void> delete(String id);
}

/// Local SQLite implementation backed by [WalletDao].
class LocalWalletRepository implements WalletRepository {
  LocalWalletRepository(this._dao);

  final WalletDao _dao;

  @override
  Stream<List<WalletModel>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(WalletModel.fromRow).toList());

  @override
  Stream<List<WalletModel>> watchActive() =>
      _dao.watchActive().map((rows) => rows.map(WalletModel.fromRow).toList());

  @override
  Stream<WalletModel?> watchById(String id) => _dao
      .watchById(id)
      .map((row) => row == null ? null : WalletModel.fromRow(row));

  @override
  Future<WalletModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : WalletModel.fromRow(row);
  }

  @override
  Future<List<WalletModel>> getActive() async =>
      (await _dao.getActive()).map(WalletModel.fromRow).toList();

  @override
  Future<List<WalletModel>> getAll() async =>
      (await _dao.watchAll().first).map(WalletModel.fromRow).toList();

  @override
  Future<WalletModel> create({
    required String name,
    required WalletType type,
    required String currency,
    required String color,
    required String icon,
    required double initialBalance,
  }) async {
    final now = DateTime.now();
    final model = WalletModel(
      id: _newId(),
      name: name,
      type: type,
      currency: currency,
      balance: initialBalance,
      color: color,
      icon: icon,
      createdAt: now,
      updatedAt: now,
    );
    await _dao.upsert(_toRow(model));
    return model;
  }

  @override
  Future<void> update(WalletModel wallet) async {
    await _dao.upsert(_toRow(wallet.copyWith(updatedAt: DateTime.now())));
  }

  @override
  Future<void> setBalance(String id, double balance) =>
      _dao.setBalance(id, balance);

  @override
  Future<void> setArchived(String id, bool archived) =>
      _dao.setArchived(id, archived);

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  String _newId() => 'wallet-${DateTime.now().microsecondsSinceEpoch}';

  Wallet _toRow(WalletModel m) => Wallet(
    id: m.id,
    name: m.name,
    type: m.type,
    currency: m.currency,
    balance: m.balance,
    color: m.color,
    icon: m.icon,
    isArchived: m.isArchived,
    createdAt: m.createdAt,
    updatedAt: m.updatedAt,
  );
}
