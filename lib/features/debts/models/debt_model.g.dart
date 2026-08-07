// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'debt_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DebtModel _$DebtModelFromJson(Map<String, dynamic> json) => _DebtModel(
  id: json['id'] as String,
  title: json['title'] as String,
  direction:
      $enumDecodeNullable(_$DebtDirectionEnumMap, json['direction']) ??
      DebtDirection.borrowed,
  totalAmount: (json['totalAmount'] as num).toDouble(),
  paidAmount: (json['paidAmount'] as num?)?.toDouble() ?? 0,
  dueDate: json['dueDate'] == null
      ? null
      : DateTime.parse(json['dueDate'] as String),
  reminderDate: json['reminderDate'] == null
      ? null
      : DateTime.parse(json['reminderDate'] as String),
  notes: json['notes'] as String?,
  isSettled: json['isSettled'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$DebtModelToJson(_DebtModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'direction': _$DebtDirectionEnumMap[instance.direction]!,
      'totalAmount': instance.totalAmount,
      'paidAmount': instance.paidAmount,
      'dueDate': instance.dueDate?.toIso8601String(),
      'reminderDate': instance.reminderDate?.toIso8601String(),
      'notes': instance.notes,
      'isSettled': instance.isSettled,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$DebtDirectionEnumMap = {
  DebtDirection.borrowed: 'borrowed',
  DebtDirection.lent: 'lent',
};
