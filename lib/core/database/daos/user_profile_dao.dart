import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables.dart';

part 'user_profile_dao.g.dart';

@DriftAccessor(tables: [UserProfiles])
class UserProfileDao extends DatabaseAccessor<AppDatabase>
    with _$UserProfileDaoMixin {
  UserProfileDao(super.db);

  Future<UserProfile?> getProfile() => select(userProfiles).getSingleOrNull();

  Stream<UserProfile?> watchProfile() =>
      select(userProfiles).watchSingleOrNull();

  Future<void> upsert(UserProfile profile) =>
      into(userProfiles).insertOnConflictUpdate(profile);

  Future<void> deleteProfile() async {
    final profile = await getProfile();
    if (profile != null) {
      await (delete(userProfiles)..where((t) => t.id.equals(profile.id))).go();
    }
  }
}
