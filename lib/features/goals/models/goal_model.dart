import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';

part 'goal_model.freezed.dart';
part 'goal_model.g.dart';

/// Domain model for a savings goal.
@freezed
abstract class GoalModel with _$GoalModel {
  const factory GoalModel({
    required String id,
    required String name,
    required double targetAmount,
    @Default(0) double currentAmount,
    DateTime? deadline,
    @Default('flag') String icon,
    @Default('#2E7D32') String color,
    String? notes,
    @Default(false) bool isCompleted,
    required DateTime createdAt,
  }) = _GoalModel;

  const GoalModel._();

  factory GoalModel.fromJson(Map<String, dynamic> json) =>
      _$GoalModelFromJson(json);

  factory GoalModel.fromRow(Goal row) => GoalModel(
    id: row.id,
    name: row.name,
    targetAmount: row.targetAmount,
    currentAmount: row.currentAmount,
    deadline: row.deadline,
    icon: row.icon,
    color: row.color,
    notes: row.notes,
    isCompleted: row.isCompleted,
    createdAt: row.createdAt,
  );

  /// Progress 0.0 - 1.0+ (above 1 = exceeded).
  double get progress => targetAmount <= 0 ? 0 : currentAmount / targetAmount;

  bool get isComplete => currentAmount >= targetAmount;
}
