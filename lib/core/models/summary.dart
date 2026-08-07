/// Aggregate results returned by DAOs / repositories.
library;

/// Income + expense totals for a period.
class PeriodSummary {
  const PeriodSummary({required this.income, required this.expense});

  final double income;
  final double expense;

  double get net => income - expense;

  double get savings => net > 0 ? net : 0;

  static const PeriodSummary zero = PeriodSummary(income: 0, expense: 0);

  PeriodSummary operator +(PeriodSummary other) => PeriodSummary(
    income: income + other.income,
    expense: expense + other.expense,
  );
}

/// Spending (or income) grouped by category.
class CategoryTotal {
  const CategoryTotal({
    required this.categoryId,
    required this.name,
    required this.icon,
    required this.color,
    required this.amount,
  });

  final String categoryId;
  final String name;
  final String icon;
  final String color;
  final double amount;
}

/// A single (x,y) data point for charts.
class SeriesPoint {
  const SeriesPoint({required this.label, required this.value});

  final String label;
  final double value;
}
