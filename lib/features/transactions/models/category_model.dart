import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/models/enums.dart';

part 'category_model.freezed.dart';
part 'category_model.g.dart';

/// Domain model for a transaction category.
@freezed
abstract class CategoryModel with _$CategoryModel {
  const factory CategoryModel({
    required String id,
    required String name,
    @Default(CategoryType.expense) CategoryType type,
    @Default('category') String icon,
    @Default('#2E7D32') String color,
    @Default(false) bool isDefault,
    String? parentId,
    required DateTime createdAt,
  }) = _CategoryModel;

  const CategoryModel._();

  factory CategoryModel.fromJson(Map<String, dynamic> json) =>
      _$CategoryModelFromJson(json);

  factory CategoryModel.fromRow(Category row) => CategoryModel(
    id: row.id,
    name: row.name,
    type: row.type,
    icon: row.icon,
    color: row.color,
    isDefault: row.isDefault,
    parentId: row.parentId,
    createdAt: row.createdAt,
  );
}
