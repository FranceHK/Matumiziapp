// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transaction_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TransactionModel _$TransactionModelFromJson(Map<String, dynamic> json) =>
    _TransactionModel(
      id: json['id'] as String,
      type:
          $enumDecodeNullable(_$TransactionTypeEnumMap, json['type']) ??
          TransactionType.expense,
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'] as String?,
      walletId: json['walletId'] as String,
      description: json['description'] as String?,
      merchant: json['merchant'] as String?,
      date: DateTime.parse(json['date'] as String),
      location: json['location'] as String?,
      paymentMethod: $enumDecodeNullable(
        _$PaymentMethodEnumMap,
        json['paymentMethod'],
      ),
      tags:
          (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
          const <String>[],
      receiptPath: json['receiptPath'] as String?,
      recurrence:
          $enumDecodeNullable(_$RecurrenceEnumMap, json['recurrence']) ??
          Recurrence.none,
      splitGroupId: json['splitGroupId'] as String?,
      notes: json['notes'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );

Map<String, dynamic> _$TransactionModelToJson(_TransactionModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$TransactionTypeEnumMap[instance.type]!,
      'amount': instance.amount,
      'categoryId': instance.categoryId,
      'walletId': instance.walletId,
      'description': instance.description,
      'merchant': instance.merchant,
      'date': instance.date.toIso8601String(),
      'location': instance.location,
      'paymentMethod': _$PaymentMethodEnumMap[instance.paymentMethod],
      'tags': instance.tags,
      'receiptPath': instance.receiptPath,
      'recurrence': _$RecurrenceEnumMap[instance.recurrence]!,
      'splitGroupId': instance.splitGroupId,
      'notes': instance.notes,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$TransactionTypeEnumMap = {
  TransactionType.income: 'income',
  TransactionType.expense: 'expense',
};

const _$PaymentMethodEnumMap = {
  PaymentMethod.cash: 'cash',
  PaymentMethod.card: 'card',
  PaymentMethod.bankTransfer: 'bankTransfer',
  PaymentMethod.mobileMoney: 'mobileMoney',
  PaymentMethod.cheque: 'cheque',
  PaymentMethod.other: 'other',
};

const _$RecurrenceEnumMap = {
  Recurrence.none: 'none',
  Recurrence.daily: 'daily',
  Recurrence.weekly: 'weekly',
  Recurrence.monthly: 'monthly',
  Recurrence.yearly: 'yearly',
};
