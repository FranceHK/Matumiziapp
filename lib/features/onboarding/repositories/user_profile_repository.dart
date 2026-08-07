import '../../../core/database/app_database.dart';
import '../../../core/database/daos/user_profile_dao.dart';
import '../models/user_profile_model.dart';

/// Data contract for the user profile.
abstract interface class UserProfileRepository {
  Stream<UserProfileModel?> watchProfile();
  Future<UserProfileModel?> getProfile();
  Future<UserProfileModel> create({
    String? id,
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
    String currencyCode,
  });
  Future<void> update(UserProfileModel profile);
  Future<void> deleteProfile();
}

/// Local SQLite implementation.
class LocalUserProfileRepository implements UserProfileRepository {
  LocalUserProfileRepository(this._dao);

  final UserProfileDao _dao;

  @override
  Stream<UserProfileModel?> watchProfile() => _dao.watchProfile().map(
    (row) => row == null ? null : UserProfileModel.fromRow(row),
  );

  @override
  Future<UserProfileModel?> getProfile() async {
    final row = await _dao.getProfile();
    return row == null ? null : UserProfileModel.fromRow(row);
  }

  @override
  Future<UserProfileModel> create({
    String? id,
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
    String currencyCode = 'TZS',
  }) async {
    final model = UserProfileModel(
      id: id ?? 'user-${DateTime.now().microsecondsSinceEpoch}',
      firstName: firstName,
      lastName: lastName,
      email: email,
      phone: phone,
      currencyCode: currencyCode,
      createdAt: DateTime.now(),
    );
    await _dao.upsert(_toRow(model));
    return model;
  }

  @override
  Future<void> update(UserProfileModel profile) => _dao.upsert(_toRow(profile));

  @override
  Future<void> deleteProfile() => _dao.deleteProfile();

  UserProfile _toRow(UserProfileModel m) => UserProfile(
    id: m.id,
    firstName: m.firstName,
    lastName: m.lastName,
    email: m.email,
    phone: m.phone,
    currencyCode: m.currencyCode,
    createdAt: m.createdAt,
  );
}
