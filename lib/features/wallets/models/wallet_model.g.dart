// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_WalletModel _$WalletModelFromJson(Map<String, dynamic> json) => _WalletModel(
  id: json['id'] as String,
  name: json['name'] as String,
  type:
      $enumDecodeNullable(_$WalletTypeEnumMap, json['type']) ?? WalletType.cash,
  currency: json['currency'] as String? ?? 'USD',
  balance: (json['balance'] as num?)?.toDouble() ?? 0,
  color: json['color'] as String? ?? '#2E7D32',
  icon: json['icon'] as String? ?? 'account_balance_wallet',
  isArchived: json['isArchived'] as bool? ?? false,
  createdAt: DateTime.parse(json['createdAt'] as String),
  updatedAt: DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$WalletModelToJson(_WalletModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$WalletTypeEnumMap[instance.type]!,
      'currency': instance.currency,
      'balance': instance.balance,
      'color': instance.color,
      'icon': instance.icon,
      'isArchived': instance.isArchived,
      'createdAt': instance.createdAt.toIso8601String(),
      'updatedAt': instance.updatedAt.toIso8601String(),
    };

const _$WalletTypeEnumMap = {
  WalletType.cash: 'cash',
  WalletType.bank: 'bank',
  WalletType.mobileMoney: 'mobileMoney',
  WalletType.savings: 'savings',
  WalletType.business: 'business',
  WalletType.credit: 'credit',
};
