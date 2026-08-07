// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'category_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_CategoryModel _$CategoryModelFromJson(Map<String, dynamic> json) =>
    _CategoryModel(
      id: json['id'] as String,
      name: json['name'] as String,
      type:
          $enumDecodeNullable(_$CategoryTypeEnumMap, json['type']) ??
          CategoryType.expense,
      icon: json['icon'] as String? ?? 'category',
      color: json['color'] as String? ?? '#2E7D32',
      isDefault: json['isDefault'] as bool? ?? false,
      parentId: json['parentId'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );

Map<String, dynamic> _$CategoryModelToJson(_CategoryModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'type': _$CategoryTypeEnumMap[instance.type]!,
      'icon': instance.icon,
      'color': instance.color,
      'isDefault': instance.isDefault,
      'parentId': instance.parentId,
      'createdAt': instance.createdAt.toIso8601String(),
    };

const _$CategoryTypeEnumMap = {
  CategoryType.income: 'income',
  CategoryType.expense: 'expense',
};
