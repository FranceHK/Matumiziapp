import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/enums.dart';

part 'budget_model.freezed.dart';
part 'budget_model.g.dart';

/// Domain model for a spending budget.
@freezed
abstract class BudgetModel with _$BudgetModel {
  const factory BudgetModel({
    required String id,
    required String name,
    String? categoryId,
    required double amount,
    @Default(BudgetPeriod.monthly) BudgetPeriod period,
    required DateTime startDate,
    DateTime? endDate,
    @Default(true) bool isActive,
    required DateTime createdAt,
  }) = _BudgetModel;

  const BudgetModel._();

  factory BudgetModel.fromJson(Map<String, dynamic> json) =>
      _$BudgetModelFromJson(json);

  factory BudgetModel.fromRow(Budget row) => BudgetModel(
    id: row.id,
    name: row.name,
    categoryId: row.categoryId,
    amount: row.amount,
    period: row.period,
    startDate: row.startDate,
    endDate: row.endDate,
    isActive: row.isActive,
    createdAt: row.createdAt,
  );

  /// Whether the budget window contains [date].
  bool covers(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    if (day.isBefore(
      DateTime(startDate.year, startDate.month, startDate.day),
    )) {
      return false;
    }
    if (endDate != null) {
      final end = DateTime(endDate!.year, endDate!.month, endDate!.day);
      if (day.isAfter(end)) return false;
    }
    return true;
  }
}
