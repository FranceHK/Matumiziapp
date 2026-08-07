import '../../../core/database/app_database.dart';
import '../../../core/database/daos/category_dao.dart';
import '../../../core/models/enums.dart';
import '../models/category_model.dart';

/// Data contract for categories.
abstract interface class CategoryRepository {
  Stream<List<CategoryModel>> watchAll();
  Stream<List<CategoryModel>> watchByType(CategoryType type);
  Future<List<CategoryModel>> getByType(CategoryType type);
  Future<CategoryModel?> getById(String id);
  Future<CategoryModel> create({
    required String name,
    required CategoryType type,
    String icon,
    String color,
  });
  Future<void> delete(String id);
}

/// Local SQLite implementation backed by [CategoryDao].
class LocalCategoryRepository implements CategoryRepository {
  LocalCategoryRepository(this._dao);

  final CategoryDao _dao;

  @override
  Stream<List<CategoryModel>> watchAll() =>
      _dao.watchAll().map((rows) => rows.map(CategoryModel.fromRow).toList());

  @override
  Stream<List<CategoryModel>> watchByType(CategoryType type) => _dao
      .watchByType(type)
      .map((rows) => rows.map(CategoryModel.fromRow).toList());

  @override
  Future<List<CategoryModel>> getByType(CategoryType type) async =>
      (await _dao.getByType(type)).map(CategoryModel.fromRow).toList();

  @override
  Future<CategoryModel?> getById(String id) async {
    final row = await _dao.getById(id);
    return row == null ? null : CategoryModel.fromRow(row);
  }

  @override
  Future<CategoryModel> create({
    required String name,
    required CategoryType type,
    String icon = 'category',
    String color = '#2E7D32',
  }) async {
    final model = CategoryModel(
      id: 'cat-${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      type: type,
      icon: icon,
      color: color,
      createdAt: DateTime.now(),
    );
    await _dao.upsert(_toRow(model));
    return model;
  }

  @override
  Future<void> delete(String id) => _dao.deleteById(id);

  Category _toRow(CategoryModel m) => Category(
    id: m.id,
    name: m.name,
    type: m.type,
    icon: m.icon,
    color: m.color,
    isDefault: m.isDefault,
    parentId: m.parentId,
    createdAt: m.createdAt,
  );
}
