import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/database/app_database.dart';

part 'user_profile_model.freezed.dart';
part 'user_profile_model.g.dart';

/// The user's profile, captured during onboarding.
@freezed
abstract class UserProfileModel with _$UserProfileModel {
  const factory UserProfileModel({
    required String id,
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
    @Default('TZS') String currencyCode,
    required DateTime createdAt,
  }) = _UserProfileModel;

  const UserProfileModel._();

  factory UserProfileModel.fromJson(Map<String, dynamic> json) =>
      _$UserProfileModelFromJson(json);

  factory UserProfileModel.fromRow(UserProfile row) => UserProfileModel(
    id: row.id,
    firstName: row.firstName,
    lastName: row.lastName,
    email: row.email,
    phone: row.phone,
    currencyCode: row.currencyCode,
    createdAt: row.createdAt,
  );

  /// e.g. "Adaeze Okafor".
  String get fullName => '$firstName $lastName'.trim();
}
