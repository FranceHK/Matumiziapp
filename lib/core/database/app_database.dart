import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/enums.dart';
import 'seed.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Offline-first SQLite store for the whole app.
///
/// Opening is delegated to `drift_flutter`, which wires the correct native
/// SQLite library per platform. DAOs expose focused query/command APIs;
/// feature repositories sit on top of them and remain swappable for cloud
/// sync later.
@DriftDatabase(
  tables: <Type>[
    UserProfiles,
    Wallets,
    Categories,
    Transactions,
    Budgets,
    Goals,
    Debts,
    DebtPayments,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'smartspend'));

  AppDatabase.forTesting(super.e);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator m) async {
      await m.createAll();
      await _insertSeedData();
    },
    onUpgrade: (Migrator m, int from, int to) async {
      if (from < 2) {
        await m.createTable(userProfiles);
      }
    },
  );

  /// Writes default categories and a starter wallet on first launch.
  Future<void> _insertSeedData() async {
    final now = DateTime.now();
    await batch((Batch batch) {
      batch.insertAll(categories, <CategoriesCompanion>[
        for (final c in SeedData.categories)
          CategoriesCompanion.insert(
            id: 'cat-${c.name.toLowerCase().replaceAll(' ', '-').replaceAll('&', 'and')}',
            name: c.name,
            type: c.type,
            icon: Value<String>(c.icon),
            color: Value<String>(c.color),
            isDefault: const Value<bool>(true),
            createdAt: now,
          ),
      ]);
      batch.insert(
        wallets,
        WalletsCompanion.insert(
          id: SeedData.defaultWalletId,
          name: SeedData.defaultWalletName,
          type: const Value<WalletType>(WalletType.cash),
          createdAt: now,
          updatedAt: now,
        ),
      );
    });
  }
}
