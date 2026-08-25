import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../models/app_settings.dart';

/// Turns the whole local database into a JSON snapshot and puts one back.
///
/// The phone stays the source of truth — this exists so a user who loses or
/// replaces their device does not lose their records. It is deliberately a
/// full replace rather than a merge: merging two divergent copies needs
/// conflict resolution, which is a different (much larger) feature.
class BackupService {
  BackupService(this._db);

  final AppDatabase _db;

  /// Bumped whenever the snapshot layout changes in a way older builds cannot
  /// read. Restore refuses anything newer than it understands.
  static const int schemaVersion = 1;

  Future<Map<String, dynamic>> export(AppSettings settings) async {
    return {
      'schemaVersion': schemaVersion,
      'exportedAt': DateTime.now().toIso8601String(),
      'settings': settings.toJson(),
      'tables': {
        'userProfiles': await _rows(_db.userProfiles),
        'wallets': await _rows(_db.wallets),
        'categories': await _rows(_db.categories),
        'transactions': await _rows(_db.transactions),
        'budgets': await _rows(_db.budgets),
        'goals': await _rows(_db.goals),
        'debts': await _rows(_db.debts),
        'debtPayments': await _rows(_db.debtPayments),
      },
    };
  }

  /// Replaces every local table with the snapshot's contents.
  ///
  /// Runs in one transaction, so a failure part-way leaves the existing data
  /// untouched rather than half-wiped.
  Future<AppSettings?> restore(Map<String, dynamic> snapshot) async {
    final version = (snapshot['schemaVersion'] as num?)?.toInt() ?? 1;
    if (version > schemaVersion) {
      throw const BackupIncompatibleException(
        'Nakala hii ilitengenezwa na toleo jipya zaidi la app. '
        'Sasisha app kwanza.',
      );
    }

    final tables = snapshot['tables'];
    if (tables is! Map) {
      throw const BackupIncompatibleException('Nakala haina data sahihi.');
    }

    await _db.transaction(() async {
      // Children first: rows that point at other rows have to go before the
      // rows they reference are removed.
      await _db.delete(_db.debtPayments).go();
      await _db.delete(_db.transactions).go();
      await _db.delete(_db.budgets).go();
      await _db.delete(_db.goals).go();
      await _db.delete(_db.debts).go();
      await _db.delete(_db.categories).go();
      await _db.delete(_db.wallets).go();
      await _db.delete(_db.userProfiles).go();

      // …and parents first on the way back in.
      await _insert(
        _db.userProfiles,
        tables['userProfiles'],
        UserProfile.fromJson,
      );
      await _insert(_db.wallets, tables['wallets'], Wallet.fromJson);
      await _insert(_db.categories, tables['categories'], Category.fromJson);
      await _insert(_db.debts, tables['debts'], Debt.fromJson);
      await _insert(
        _db.transactions,
        tables['transactions'],
        Transaction.fromJson,
      );
      await _insert(_db.budgets, tables['budgets'], Budget.fromJson);
      await _insert(_db.goals, tables['goals'], Goal.fromJson);
      await _insert(
        _db.debtPayments,
        tables['debtPayments'],
        DebtPayment.fromJson,
      );
    });

    final rawSettings = snapshot['settings'];
    if (rawSettings is Map) {
      try {
        return AppSettings.fromJson(Map<String, dynamic>.from(rawSettings));
      } catch (_) {
        // Preferences are a nicety; never fail a restore over them.
        return null;
      }
    }
    return null;
  }

  /// Row counts, for showing the user what a snapshot actually holds.
  static Map<String, int> summarise(Map<String, dynamic> snapshot) {
    final tables = snapshot['tables'];
    if (tables is! Map) return const {};
    return {
      for (final entry in tables.entries)
        entry.key as String: (entry.value as List?)?.length ?? 0,
    };
  }

  Future<List<Map<String, dynamic>>> _rows(
    TableInfo<Table, dynamic> table,
  ) async {
    final rows = await _db.select(table).get();
    return [for (final row in rows) (row as DataClass).toJson()];
  }

  Future<void> _insert<T extends Insertable<dynamic>>(
    TableInfo<Table, dynamic> table,
    dynamic raw,
    T Function(Map<String, dynamic>) fromJson,
  ) async {
    if (raw is! List) return;
    await _db.batch((batch) {
      for (final item in raw) {
        if (item is Map) {
          batch.insert(
            table,
            fromJson(Map<String, dynamic>.from(item)),
            mode: InsertMode.insertOrReplace,
          );
        }
      }
    });
  }
}

/// A snapshot this build cannot safely read.
class BackupIncompatibleException implements Exception {
  const BackupIncompatibleException(this.message);
  final String message;

  @override
  String toString() => message;
}
