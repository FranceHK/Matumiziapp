import 'dart:convert';

import 'package:drift/drift.dart';

import '../models/enums.dart';

// ---------------------------------------------------------------------------
// Shared type converters
// ---------------------------------------------------------------------------

/// Converts a JSON-encoded string column into a `List<String>`.
class StringListConverter extends TypeConverter<List<String>, String> {
  const StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}

// ---------------------------------------------------------------------------
// Tables
// ---------------------------------------------------------------------------

/// The registered user profile created during onboarding.
class UserProfiles extends Table {
  TextColumn get id => text()();

  TextColumn get firstName => text()();

  TextColumn get lastName => text()();

  TextColumn get email => text()();

  TextColumn get phone => text().nullable()();

  /// ISO currency code chosen at sign-up, e.g. "TZS".
  TextColumn get currencyCode => text().withDefault(const Constant('TZS'))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A wallet (account) the user tracks money in.
class Wallets extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get type =>
      textEnum<WalletType>().withDefault(const Constant('cash'))();

  TextColumn get currency => text().withDefault(const Constant('USD'))();

  RealColumn get balance => real().withDefault(const Constant(0))();

  /// Hex color string, e.g. "#2E7D32".
  TextColumn get color => text().withDefault(const Constant('#2E7D32'))();

  /// Material icon codepoint name, e.g. "account_balance_wallet".
  TextColumn get icon =>
      text().withDefault(const Constant('account_balance_wallet'))();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Transaction categories. Default rows are seeded on first launch.
class Categories extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  TextColumn get type => textEnum<CategoryType>()();

  /// Material icon codepoint name.
  TextColumn get icon => text().withDefault(const Constant('category'))();

  /// Hex color string, e.g. "#FFC107".
  TextColumn get color => text().withDefault(const Constant('#2E7D32'))();

  /// Whether this category was shipped with the app (vs user-created).
  BoolColumn get isDefault => boolean().withDefault(const Constant(false))();

  /// Parent category id (for grouping), if any.
  TextColumn get parentId => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A single income or expense record.
class Transactions extends Table {
  TextColumn get id => text()();

  TextColumn get type => textEnum<TransactionType>()();

  RealColumn get amount => real()();

  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  TextColumn get walletId => text().references(Wallets, #id)();

  TextColumn get description => text().nullable()();

  TextColumn get merchant => text().nullable()();

  DateTimeColumn get date => dateTime()();

  TextColumn get location => text().nullable()();

  TextColumn get paymentMethod => textEnum<PaymentMethod>().nullable()();

  /// JSON array of tag strings.
  TextColumn get tags => text().map(const StringListConverter()).nullable()();

  /// Local file path to a receipt image.
  TextColumn get receiptPath => text().nullable()();

  TextColumn get recurrence =>
      textEnum<Recurrence>().withDefault(const Constant('none'))();

  /// Shared id for transactions split across wallets/categories.
  TextColumn get splitGroupId => text().nullable()();

  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A spending limit over a window, optionally scoped to one category.
class Budgets extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  /// When null the budget covers all expense categories.
  TextColumn get categoryId => text().nullable().references(Categories, #id)();

  RealColumn get amount => real()();

  TextColumn get period =>
      textEnum<BudgetPeriod>().withDefault(const Constant('monthly'))();

  DateTimeColumn get startDate => dateTime()();

  /// Optional explicit end; otherwise derived from [period].
  DateTimeColumn get endDate => dateTime().nullable()();

  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A savings goal.
class Goals extends Table {
  TextColumn get id => text()();

  TextColumn get name => text()();

  RealColumn get targetAmount => real()();

  RealColumn get currentAmount => real().withDefault(const Constant(0))();

  DateTimeColumn get deadline => dateTime().nullable()();

  /// Material icon codepoint name.
  TextColumn get icon => text().withDefault(const Constant('flag'))();

  /// Hex color string.
  TextColumn get color => text().withDefault(const Constant('#2E7D32'))();

  TextColumn get notes => text().nullable()();

  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A debt record — money borrowed (owed by the user) or lent (owed to user).
class Debts extends Table {
  TextColumn get id => text()();

  TextColumn get title => text()();

  TextColumn get direction => textEnum<DebtDirection>()();

  RealColumn get totalAmount => real()();

  RealColumn get paidAmount => real().withDefault(const Constant(0))();

  DateTimeColumn get dueDate => dateTime().nullable()();

  DateTimeColumn get reminderDate => dateTime().nullable()();

  TextColumn get notes => text().nullable()();

  BoolColumn get isSettled => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// A payment made toward a [Debts] record.
class DebtPayments extends Table {
  TextColumn get id => text()();

  TextColumn get debtId => text().references(Debts, #id)();

  RealColumn get amount => real()();

  DateTimeColumn get date => dateTime()();

  TextColumn get notes => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
