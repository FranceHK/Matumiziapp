import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/enums.dart';

part 'transaction_model.freezed.dart';
part 'transaction_model.g.dart';

/// Domain model for a single income or expense record.
@freezed
abstract class TransactionModel with _$TransactionModel {
  const factory TransactionModel({
    required String id,
    @Default(TransactionType.expense) TransactionType type,
    required double amount,
    String? categoryId,
    required String walletId,
    String? description,
    String? merchant,
    required DateTime date,
    String? location,
    PaymentMethod? paymentMethod,
    @Default(<String>[]) List<String> tags,
    String? receiptPath,
    @Default(Recurrence.none) Recurrence recurrence,
    String? splitGroupId,
    String? notes,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TransactionModel;

  const TransactionModel._();

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      _$TransactionModelFromJson(json);

  factory TransactionModel.fromRow(Transaction row) => TransactionModel(
    id: row.id,
    type: row.type,
    amount: row.amount,
    categoryId: row.categoryId,
    walletId: row.walletId,
    description: row.description,
    merchant: row.merchant,
    date: row.date,
    location: row.location,
    paymentMethod: row.paymentMethod,
    tags: row.tags ?? const <String>[],
    receiptPath: row.receiptPath,
    recurrence: row.recurrence,
    splitGroupId: row.splitGroupId,
    notes: row.notes,
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
  );

  /// A transaction that increases balance.
  bool get isIncome => type.isIncome;

  /// Display title: description, merchant, or a type fallback.
  String get displayTitle {
    if (description != null && description!.trim().isNotEmpty)
      return description!;
    if (merchant != null && merchant!.trim().isNotEmpty) return merchant!;
    return isIncome ? 'Income' : 'Expense';
  }
}
