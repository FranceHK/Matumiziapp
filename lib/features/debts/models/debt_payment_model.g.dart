// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_payment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DebtPaymentModel _$DebtPaymentModelFromJson(Map<String, dynamic> json) =>
    _DebtPaymentModel(
      id: json['id'] as String,
      debtId: json['debtId'] as String,
      amount: (json['amount'] as num).toDouble(),
      date: DateTime.parse(json['date'] as String),
      notes: json['notes'] as String?,
    );

Map<String, dynamic> _$DebtPaymentModelToJson(_DebtPaymentModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'debtId': instance.debtId,
      'amount': instance.amount,
      'date': instance.date.toIso8601String(),
      'notes': instance.notes,
    };
