import 'package:drift/drift.dart';

import '../../models/enums.dart';
import '../app_database.dart';
import '../tables.dart';

part 'category_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoryDao extends DatabaseAccessor<AppDatabase>
    with _$CategoryDaoMixin {
  CategoryDao(super.db);

  Stream<List<Category>> watchAll() => (select(
    categories,
  )..orderBy([(t) => OrderingTerm(expression: t.name)])).watch();

  Stream<List<Category>> watchByType(CategoryType type) =>
      (select(categories)
            ..where((t) => t.type.equalsValue(type))
            ..orderBy([(t) => OrderingTerm(expression: t.name)]))
          .watch();

  Future<List<Category>> getByType(CategoryType type) =>
      (select(categories)
            ..where((t) => t.type.equalsValue(type))
            ..orderBy([(t) => OrderingTerm(expression: t.name)]))
          .get();

  Future<Category?> getById(String id) =>
      (select(categories)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<void> upsert(Category category) =>
      into(categories).insertOnConflictUpdate(category);

  Future<void> deleteById(String id) =>
      (delete(categories)..where((t) => t.id.equals(id))).go();
}
