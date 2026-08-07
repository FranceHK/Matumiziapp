// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'app_settings.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AppSettings {

 String get themeMode; String get locale; String get currencyCode; bool get appLockEnabled; bool get biometricEnabled; int get autoLockTimeoutSeconds; String get unlockMethod; bool get notificationsEnabled; bool get soundEnabled; String? get defaultWalletId; bool get recordReminderEnabled; bool get dailyReminderEnabled; bool get weeklySummaryEnabled; bool get budgetAlertEnabled;/// File name (without extension) of the chosen unlock sound — see
/// [UnlockSounds] for the available options.
 String get unlockSound;/// Asset key of the cover image behind the profile card — see
/// [ProfileBanners] for the bundled options.
 String get profileBanner;/// Absolute path to the profile photo the user picked from their device.
/// Empty means "no photo" and the card falls back to their initials.
 String get avatarPath;
/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AppSettingsCopyWith<AppSettings> get copyWith => _$AppSettingsCopyWithImpl<AppSettings>(this as AppSettings, _$identity);

  /// Serializes this AppSettings to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.biometricEnabled, biometricEnabled) || other.biometricEnabled == biometricEnabled)&&(identical(other.autoLockTimeoutSeconds, autoLockTimeoutSeconds) || other.autoLockTimeoutSeconds == autoLockTimeoutSeconds)&&(identical(other.unlockMethod, unlockMethod) || other.unlockMethod == unlockMethod)&&(identical(other.notificationsEnabled, notificationsEnabled) || other.notificationsEnabled == notificationsEnabled)&&(identical(other.soundEnabled, soundEnabled) || other.soundEnabled == soundEnabled)&&(identical(other.defaultWalletId, defaultWalletId) || other.defaultWalletId == defaultWalletId)&&(identical(other.recordReminderEnabled, recordReminderEnabled) || other.recordReminderEnabled == recordReminderEnabled)&&(identical(other.dailyReminderEnabled, dailyReminderEnabled) || other.dailyReminderEnabled == dailyReminderEnabled)&&(identical(other.weeklySummaryEnabled, weeklySummaryEnabled) || other.weeklySummaryEnabled == weeklySummaryEnabled)&&(identical(other.budgetAlertEnabled, budgetAlertEnabled) || other.budgetAlertEnabled == budgetAlertEnabled)&&(identical(other.unlockSound, unlockSound) || other.unlockSound == unlockSound)&&(identical(other.profileBanner, profileBanner) || other.profileBanner == profileBanner)&&(identical(other.avatarPath, avatarPath) || other.avatarPath == avatarPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,themeMode,locale,currencyCode,appLockEnabled,biometricEnabled,autoLockTimeoutSeconds,unlockMethod,notificationsEnabled,soundEnabled,defaultWalletId,recordReminderEnabled,dailyReminderEnabled,weeklySummaryEnabled,budgetAlertEnabled,unlockSound,profileBanner,avatarPath);

@override
String toString() {
  return 'AppSettings(themeMode: $themeMode, locale: $locale, currencyCode: $currencyCode, appLockEnabled: $appLockEnabled, biometricEnabled: $biometricEnabled, autoLockTimeoutSeconds: $autoLockTimeoutSeconds, unlockMethod: $unlockMethod, notificationsEnabled: $notificationsEnabled, soundEnabled: $soundEnabled, defaultWalletId: $defaultWalletId, recordReminderEnabled: $recordReminderEnabled, dailyReminderEnabled: $dailyReminderEnabled, weeklySummaryEnabled: $weeklySummaryEnabled, budgetAlertEnabled: $budgetAlertEnabled, unlockSound: $unlockSound, profileBanner: $profileBanner, avatarPath: $avatarPath)';
}


}

/// @nodoc
abstract mixin class $AppSettingsCopyWith<$Res>  {
  factory $AppSettingsCopyWith(AppSettings value, $Res Function(AppSettings) _then) = _$AppSettingsCopyWithImpl;
@useResult
$Res call({
 String themeMode, String locale, String currencyCode, bool appLockEnabled, bool biometricEnabled, int autoLockTimeoutSeconds, String unlockMethod, bool notificationsEnabled, bool soundEnabled, String? defaultWalletId, bool recordReminderEnabled, bool dailyReminderEnabled, bool weeklySummaryEnabled, bool budgetAlertEnabled, String unlockSound, String profileBanner, String avatarPath
});




}
/// @nodoc
class _$AppSettingsCopyWithImpl<$Res>
    implements $AppSettingsCopyWith<$Res> {
  _$AppSettingsCopyWithImpl(this._self, this._then);

  final AppSettings _self;
  final $Res Function(AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? themeMode = null,Object? locale = null,Object? currencyCode = null,Object? appLockEnabled = null,Object? biometricEnabled = null,Object? autoLockTimeoutSeconds = null,Object? unlockMethod = null,Object? notificationsEnabled = null,Object? soundEnabled = null,Object? defaultWalletId = freezed,Object? recordReminderEnabled = null,Object? dailyReminderEnabled = null,Object? weeklySummaryEnabled = null,Object? budgetAlertEnabled = null,Object? unlockSound = null,Object? profileBanner = null,Object? avatarPath = null,}) {
  return _then(_self.copyWith(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,biometricEnabled: null == biometricEnabled ? _self.biometricEnabled : biometricEnabled // ignore: cast_nullable_to_non_nullable
as bool,autoLockTimeoutSeconds: null == autoLockTimeoutSeconds ? _self.autoLockTimeoutSeconds : autoLockTimeoutSeconds // ignore: cast_nullable_to_non_nullable
as int,unlockMethod: null == unlockMethod ? _self.unlockMethod : unlockMethod // ignore: cast_nullable_to_non_nullable
as String,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,defaultWalletId: freezed == defaultWalletId ? _self.defaultWalletId : defaultWalletId // ignore: cast_nullable_to_non_nullable
as String?,recordReminderEnabled: null == recordReminderEnabled ? _self.recordReminderEnabled : recordReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,dailyReminderEnabled: null == dailyReminderEnabled ? _self.dailyReminderEnabled : dailyReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,weeklySummaryEnabled: null == weeklySummaryEnabled ? _self.weeklySummaryEnabled : weeklySummaryEnabled // ignore: cast_nullable_to_non_nullable
as bool,budgetAlertEnabled: null == budgetAlertEnabled ? _self.budgetAlertEnabled : budgetAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,unlockSound: null == unlockSound ? _self.unlockSound : unlockSound // ignore: cast_nullable_to_non_nullable
as String,profileBanner: null == profileBanner ? _self.profileBanner : profileBanner // ignore: cast_nullable_to_non_nullable
as String,avatarPath: null == avatarPath ? _self.avatarPath : avatarPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [AppSettings].
extension AppSettingsPatterns on AppSettings {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AppSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AppSettings value)  $default,){
final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AppSettings value)?  $default,){
final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String themeMode,  String locale,  String currencyCode,  bool appLockEnabled,  bool biometricEnabled,  int autoLockTimeoutSeconds,  String unlockMethod,  bool notificationsEnabled,  bool soundEnabled,  String? defaultWalletId,  bool recordReminderEnabled,  bool dailyReminderEnabled,  bool weeklySummaryEnabled,  bool budgetAlertEnabled,  String unlockSound,  String profileBanner,  String avatarPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.locale,_that.currencyCode,_that.appLockEnabled,_that.biometricEnabled,_that.autoLockTimeoutSeconds,_that.unlockMethod,_that.notificationsEnabled,_that.soundEnabled,_that.defaultWalletId,_that.recordReminderEnabled,_that.dailyReminderEnabled,_that.weeklySummaryEnabled,_that.budgetAlertEnabled,_that.unlockSound,_that.profileBanner,_that.avatarPath);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String themeMode,  String locale,  String currencyCode,  bool appLockEnabled,  bool biometricEnabled,  int autoLockTimeoutSeconds,  String unlockMethod,  bool notificationsEnabled,  bool soundEnabled,  String? defaultWalletId,  bool recordReminderEnabled,  bool dailyReminderEnabled,  bool weeklySummaryEnabled,  bool budgetAlertEnabled,  String unlockSound,  String profileBanner,  String avatarPath)  $default,) {final _that = this;
switch (_that) {
case _AppSettings():
return $default(_that.themeMode,_that.locale,_that.currencyCode,_that.appLockEnabled,_that.biometricEnabled,_that.autoLockTimeoutSeconds,_that.unlockMethod,_that.notificationsEnabled,_that.soundEnabled,_that.defaultWalletId,_that.recordReminderEnabled,_that.dailyReminderEnabled,_that.weeklySummaryEnabled,_that.budgetAlertEnabled,_that.unlockSound,_that.profileBanner,_that.avatarPath);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String themeMode,  String locale,  String currencyCode,  bool appLockEnabled,  bool biometricEnabled,  int autoLockTimeoutSeconds,  String unlockMethod,  bool notificationsEnabled,  bool soundEnabled,  String? defaultWalletId,  bool recordReminderEnabled,  bool dailyReminderEnabled,  bool weeklySummaryEnabled,  bool budgetAlertEnabled,  String unlockSound,  String profileBanner,  String avatarPath)?  $default,) {final _that = this;
switch (_that) {
case _AppSettings() when $default != null:
return $default(_that.themeMode,_that.locale,_that.currencyCode,_that.appLockEnabled,_that.biometricEnabled,_that.autoLockTimeoutSeconds,_that.unlockMethod,_that.notificationsEnabled,_that.soundEnabled,_that.defaultWalletId,_that.recordReminderEnabled,_that.dailyReminderEnabled,_that.weeklySummaryEnabled,_that.budgetAlertEnabled,_that.unlockSound,_that.profileBanner,_that.avatarPath);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AppSettings implements AppSettings {
  const _AppSettings({this.themeMode = 'system', this.locale = 'en', this.currencyCode = 'USD', this.appLockEnabled = false, this.biometricEnabled = false, this.autoLockTimeoutSeconds = 30, this.unlockMethod = 'both', this.notificationsEnabled = true, this.soundEnabled = true, this.defaultWalletId, this.recordReminderEnabled = true, this.dailyReminderEnabled = true, this.weeklySummaryEnabled = false, this.budgetAlertEnabled = true, this.unlockSound = 'sound1', this.profileBanner = 'banner1', this.avatarPath = ''});
  factory _AppSettings.fromJson(Map<String, dynamic> json) => _$AppSettingsFromJson(json);

@override@JsonKey() final  String themeMode;
@override@JsonKey() final  String locale;
@override@JsonKey() final  String currencyCode;
@override@JsonKey() final  bool appLockEnabled;
@override@JsonKey() final  bool biometricEnabled;
@override@JsonKey() final  int autoLockTimeoutSeconds;
@override@JsonKey() final  String unlockMethod;
@override@JsonKey() final  bool notificationsEnabled;
@override@JsonKey() final  bool soundEnabled;
@override final  String? defaultWalletId;
@override@JsonKey() final  bool recordReminderEnabled;
@override@JsonKey() final  bool dailyReminderEnabled;
@override@JsonKey() final  bool weeklySummaryEnabled;
@override@JsonKey() final  bool budgetAlertEnabled;
/// File name (without extension) of the chosen unlock sound — see
/// [UnlockSounds] for the available options.
@override@JsonKey() final  String unlockSound;
/// Asset key of the cover image behind the profile card — see
/// [ProfileBanners] for the bundled options.
@override@JsonKey() final  String profileBanner;
/// Absolute path to the profile photo the user picked from their device.
/// Empty means "no photo" and the card falls back to their initials.
@override@JsonKey() final  String avatarPath;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AppSettingsCopyWith<_AppSettings> get copyWith => __$AppSettingsCopyWithImpl<_AppSettings>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AppSettingsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _AppSettings&&(identical(other.themeMode, themeMode) || other.themeMode == themeMode)&&(identical(other.locale, locale) || other.locale == locale)&&(identical(other.currencyCode, currencyCode) || other.currencyCode == currencyCode)&&(identical(other.appLockEnabled, appLockEnabled) || other.appLockEnabled == appLockEnabled)&&(identical(other.biometricEnabled, biometricEnabled) || other.biometricEnabled == biometricEnabled)&&(identical(other.autoLockTimeoutSeconds, autoLockTimeoutSeconds) || other.autoLockTimeoutSeconds == autoLockTimeoutSeconds)&&(identical(other.unlockMethod, unlockMethod) || other.unlockMethod == unlockMethod)&&(identical(other.notificationsEnabled, notificationsEnabled) || other.notificationsEnabled == notificationsEnabled)&&(identical(other.soundEnabled, soundEnabled) || other.soundEnabled == soundEnabled)&&(identical(other.defaultWalletId, defaultWalletId) || other.defaultWalletId == defaultWalletId)&&(identical(other.recordReminderEnabled, recordReminderEnabled) || other.recordReminderEnabled == recordReminderEnabled)&&(identical(other.dailyReminderEnabled, dailyReminderEnabled) || other.dailyReminderEnabled == dailyReminderEnabled)&&(identical(other.weeklySummaryEnabled, weeklySummaryEnabled) || other.weeklySummaryEnabled == weeklySummaryEnabled)&&(identical(other.budgetAlertEnabled, budgetAlertEnabled) || other.budgetAlertEnabled == budgetAlertEnabled)&&(identical(other.unlockSound, unlockSound) || other.unlockSound == unlockSound)&&(identical(other.profileBanner, profileBanner) || other.profileBanner == profileBanner)&&(identical(other.avatarPath, avatarPath) || other.avatarPath == avatarPath));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,themeMode,locale,currencyCode,appLockEnabled,biometricEnabled,autoLockTimeoutSeconds,unlockMethod,notificationsEnabled,soundEnabled,defaultWalletId,recordReminderEnabled,dailyReminderEnabled,weeklySummaryEnabled,budgetAlertEnabled,unlockSound,profileBanner,avatarPath);

@override
String toString() {
  return 'AppSettings(themeMode: $themeMode, locale: $locale, currencyCode: $currencyCode, appLockEnabled: $appLockEnabled, biometricEnabled: $biometricEnabled, autoLockTimeoutSeconds: $autoLockTimeoutSeconds, unlockMethod: $unlockMethod, notificationsEnabled: $notificationsEnabled, soundEnabled: $soundEnabled, defaultWalletId: $defaultWalletId, recordReminderEnabled: $recordReminderEnabled, dailyReminderEnabled: $dailyReminderEnabled, weeklySummaryEnabled: $weeklySummaryEnabled, budgetAlertEnabled: $budgetAlertEnabled, unlockSound: $unlockSound, profileBanner: $profileBanner, avatarPath: $avatarPath)';
}


}

/// @nodoc
abstract mixin class _$AppSettingsCopyWith<$Res> implements $AppSettingsCopyWith<$Res> {
  factory _$AppSettingsCopyWith(_AppSettings value, $Res Function(_AppSettings) _then) = __$AppSettingsCopyWithImpl;
@override @useResult
$Res call({
 String themeMode, String locale, String currencyCode, bool appLockEnabled, bool biometricEnabled, int autoLockTimeoutSeconds, String unlockMethod, bool notificationsEnabled, bool soundEnabled, String? defaultWalletId, bool recordReminderEnabled, bool dailyReminderEnabled, bool weeklySummaryEnabled, bool budgetAlertEnabled, String unlockSound, String profileBanner, String avatarPath
});




}
/// @nodoc
class __$AppSettingsCopyWithImpl<$Res>
    implements _$AppSettingsCopyWith<$Res> {
  __$AppSettingsCopyWithImpl(this._self, this._then);

  final _AppSettings _self;
  final $Res Function(_AppSettings) _then;

/// Create a copy of AppSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? themeMode = null,Object? locale = null,Object? currencyCode = null,Object? appLockEnabled = null,Object? biometricEnabled = null,Object? autoLockTimeoutSeconds = null,Object? unlockMethod = null,Object? notificationsEnabled = null,Object? soundEnabled = null,Object? defaultWalletId = freezed,Object? recordReminderEnabled = null,Object? dailyReminderEnabled = null,Object? weeklySummaryEnabled = null,Object? budgetAlertEnabled = null,Object? unlockSound = null,Object? profileBanner = null,Object? avatarPath = null,}) {
  return _then(_AppSettings(
themeMode: null == themeMode ? _self.themeMode : themeMode // ignore: cast_nullable_to_non_nullable
as String,locale: null == locale ? _self.locale : locale // ignore: cast_nullable_to_non_nullable
as String,currencyCode: null == currencyCode ? _self.currencyCode : currencyCode // ignore: cast_nullable_to_non_nullable
as String,appLockEnabled: null == appLockEnabled ? _self.appLockEnabled : appLockEnabled // ignore: cast_nullable_to_non_nullable
as bool,biometricEnabled: null == biometricEnabled ? _self.biometricEnabled : biometricEnabled // ignore: cast_nullable_to_non_nullable
as bool,autoLockTimeoutSeconds: null == autoLockTimeoutSeconds ? _self.autoLockTimeoutSeconds : autoLockTimeoutSeconds // ignore: cast_nullable_to_non_nullable
as int,unlockMethod: null == unlockMethod ? _self.unlockMethod : unlockMethod // ignore: cast_nullable_to_non_nullable
as String,notificationsEnabled: null == notificationsEnabled ? _self.notificationsEnabled : notificationsEnabled // ignore: cast_nullable_to_non_nullable
as bool,soundEnabled: null == soundEnabled ? _self.soundEnabled : soundEnabled // ignore: cast_nullable_to_non_nullable
as bool,defaultWalletId: freezed == defaultWalletId ? _self.defaultWalletId : defaultWalletId // ignore: cast_nullable_to_non_nullable
as String?,recordReminderEnabled: null == recordReminderEnabled ? _self.recordReminderEnabled : recordReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,dailyReminderEnabled: null == dailyReminderEnabled ? _self.dailyReminderEnabled : dailyReminderEnabled // ignore: cast_nullable_to_non_nullable
as bool,weeklySummaryEnabled: null == weeklySummaryEnabled ? _self.weeklySummaryEnabled : weeklySummaryEnabled // ignore: cast_nullable_to_non_nullable
as bool,budgetAlertEnabled: null == budgetAlertEnabled ? _self.budgetAlertEnabled : budgetAlertEnabled // ignore: cast_nullable_to_non_nullable
as bool,unlockSound: null == unlockSound ? _self.unlockSound : unlockSound // ignore: cast_nullable_to_non_nullable
as String,profileBanner: null == profileBanner ? _self.profileBanner : profileBanner // ignore: cast_nullable_to_non_nullable
as String,avatarPath: null == avatarPath ? _self.avatarPath : avatarPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
