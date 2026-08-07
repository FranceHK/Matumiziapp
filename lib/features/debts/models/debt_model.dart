import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/enums.dart';

part 'debt_model.freezed.dart';
part 'debt_model.g.dart';

/// Domain model for a debt record.
@freezed
abstract class DebtModel with _$DebtModel {
  const factory DebtModel({
    required String id,
    required String title,
    @Default(DebtDirection.borrowed) DebtDirection direction,
    required double totalAmount,
    @Default(0) double paidAmount,
    DateTime? dueDate,
    DateTime? reminderDate,
    String? notes,
    @Default(false) bool isSettled,
    required DateTime createdAt,
  }) = _DebtModel;

  const DebtModel._();

  factory DebtModel.fromJson(Map<String, dynamic> json) =>
      _$DebtModelFromJson(json);

  factory DebtModel.fromRow(Debt row) => DebtModel(
    id: row.id,
    title: row.title,
    direction: row.direction,
    totalAmount: row.totalAmount,
    paidAmount: row.paidAmount,
    dueDate: row.dueDate,
    reminderDate: row.reminderDate,
    notes: row.notes,
    isSettled: row.isSettled,
    createdAt: row.createdAt,
  );

  double get remaining => (totalAmount - paidAmount).clamp(0, totalAmount);

  double get progress =>
      totalAmount <= 0 ? 0 : (paidAmount / totalAmount).clamp(0.0, 1.0);

  bool get isOverdue {
    if (dueDate == null || isSettled) return false;
    return dueDate!.isBefore(DateTime.now());
  }
}
