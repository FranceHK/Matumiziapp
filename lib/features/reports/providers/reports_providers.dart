import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/summary.dart';
import '../../transactions/models/transaction_model.dart';
import '../../transactions/providers/transaction_providers.dart';

/// Income + expense totals for a single month (report trend chart).
class MonthTotals {
  const MonthTotals({
    required this.label,
    required this.income,
    required this.expense,
  });

  final String label;
  final double income;
  final double expense;

  double get total => income + expense;
}

/// Aggregated data backing a report.
class ReportData {
  const ReportData({
    required this.months,
    required this.summary,
    required this.categoryTotals,
  });

  final List<MonthTotals> months;
  final PeriodSummary summary;
  final List<CategoryTotal> categoryTotals;
}

/// Builds a monthly income/expense series from [transactions].
List<MonthTotals> monthTotalsSeries(
  List<TransactionModel> transactions,
  DateTime start,
  DateTime end,
) {
  final months = <MonthTotals>[];
  var cursor = DateTime(start.year, start.month, 1);
  final endMonth = DateTime(end.year, end.month, 1);
  while (!cursor.isAfter(endMonth)) {
    final next = DateTime(cursor.year, cursor.month + 1, 1);
    double income = 0;
    double expense = 0;
    for (final t in transactions) {
      if (!t.date.isBefore(cursor) && t.date.isBefore(next)) {
        if (t.isIncome) {
          income += t.amount;
        } else {
          expense += t.amount;
        }
      }
    }
    months.add(
      MonthTotals(label: _monthLabel(cursor), income: income, expense: expense),
    );
    cursor = next;
  }
  return months;
}

String _monthLabel(DateTime month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return months[month.month - 1];
}

final reportDataProvider =
    FutureProvider.family<ReportData, ({DateTime start, DateTime end})>((
      ref,
      range,
    ) async {
      final transactions = await ref.watch(
        transactionsBetweenProvider(range).future,
      );
      final summary = await ref.watch(periodSummaryProvider(range).future);
      final categories = await ref.watch(
        categoryBreakdownProvider(range).future,
      );
      return ReportData(
        months: monthTotalsSeries(transactions, range.start, range.end),
        summary: summary,
        categoryTotals: categories,
      );
    });
