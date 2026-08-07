import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';

part 'debt_payment_model.freezed.dart';
part 'debt_payment_model.g.dart';

/// A payment recorded against a debt.
@freezed
abstract class DebtPaymentModel with _$DebtPaymentModel {
  const factory DebtPaymentModel({
    required String id,
    required String debtId,
    required double amount,
    required DateTime date,
    String? notes,
  }) = _DebtPaymentModel;

  const DebtPaymentModel._();

  factory DebtPaymentModel.fromJson(Map<String, dynamic> json) =>
      _$DebtPaymentModelFromJson(json);

  factory DebtPaymentModel.fromRow(DebtPayment row) => DebtPaymentModel(
    id: row.id,
    debtId: row.debtId,
    amount: row.amount,
    date: row.date,
    notes: row.notes,
  );
}
