/// Shared enum vocabulary across Matumizi Leo features.
///
/// These are stored as text in SQLite (via Drift converters) so the schema
/// stays human-readable and forward-compatible.
library;

/// Direction of money movement for a [Transaction].
enum TransactionType {
  income,
  expense;

  bool get isIncome => this == TransactionType.income;
  bool get isExpense => this == TransactionType.expense;

  /// Sign multiplier applied when summing balances.
  double get sign => isIncome ? 1 : -1;
}

/// Recurrence schedule for transactions and budgets.
enum Recurrence {
  none,
  daily,
  weekly,
  monthly,
  yearly;

  bool get isRecurring => this != Recurrence.none;
}

/// Kind of wallet a user owns.
enum WalletType {
  cash,
  bank,
  mobileMoney,
  savings,
  business,
  credit;

  String get label => switch (this) {
    WalletType.cash => 'Cash',
    WalletType.bank => 'Bank',
    WalletType.mobileMoney => 'Mobile Money',
    WalletType.savings => 'Savings Account',
    WalletType.business => 'Business',
    WalletType.credit => 'Credit Card',
  };
}

/// How a transaction was paid / received.
enum PaymentMethod {
  cash,
  card,
  bankTransfer,
  mobileMoney,
  cheque,
  other;

  String get label => switch (this) {
    PaymentMethod.cash => 'Cash',
    PaymentMethod.card => 'Card',
    PaymentMethod.bankTransfer => 'Bank Transfer',
    PaymentMethod.mobileMoney => 'Mobile Money',
    PaymentMethod.cheque => 'Cheque',
    PaymentMethod.other => 'Other',
  };
}

/// Period a budget is evaluated over.
enum BudgetPeriod {
  weekly,
  monthly,
  yearly;

  String get label => switch (this) {
    BudgetPeriod.weekly => 'Weekly',
    BudgetPeriod.monthly => 'Monthly',
    BudgetPeriod.yearly => 'Yearly',
  };
}

/// Direction of a debt record.
enum DebtDirection {
  /// Money the user owes to someone else.
  borrowed,

  /// Money the user lent to someone else.
  lent;

  String get label => this == DebtDirection.borrowed ? 'Borrowed' : 'Lent';
}

/// Reporting time windows.
enum ReportPeriod {
  daily,
  weekly,
  monthly,
  yearly,
  custom;

  String get label => switch (this) {
    ReportPeriod.daily => 'Daily',
    ReportPeriod.weekly => 'Weekly',
    ReportPeriod.monthly => 'Monthly',
    ReportPeriod.yearly => 'Yearly',
    ReportPeriod.custom => 'Custom',
  };
}

/// Type of a transaction category.
enum CategoryType {
  income,
  expense;

  bool get isIncome => this == CategoryType.income;
}
