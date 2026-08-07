import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_settings.freezed.dart';
part 'app_settings.g.dart';

/// User preferences persisted to SharedPreferences.
///
/// `themeMode` stores `'system'`, `'light'` or `'dark'`; mapped to
/// `ThemeMode` by the settings controller.
@freezed
abstract class AppSettings with _$AppSettings {
  const factory AppSettings({
    @Default('system') String themeMode,
    @Default('en') String locale,
    @Default('USD') String currencyCode,
    @Default(false) bool appLockEnabled,
    @Default(false) bool biometricEnabled,
    @Default(30) int autoLockTimeoutSeconds,
    @Default('both') String unlockMethod,
    @Default(true) bool notificationsEnabled,
    @Default(true) bool soundEnabled,
    String? defaultWalletId,
    @Default(true) bool recordReminderEnabled,
    @Default(true) bool dailyReminderEnabled,
    @Default(false) bool weeklySummaryEnabled,
    @Default(true) bool budgetAlertEnabled,

    /// File name (without extension) of the chosen unlock sound — see
    /// [UnlockSounds] for the available options.
    @Default('sound1') String unlockSound,

    /// Asset key of the cover image behind the profile card — see
    /// [ProfileBanners] for the bundled options.
    @Default('banner1') String profileBanner,

    /// Absolute path to the profile photo the user picked from their device.
    /// Empty means "no photo" and the card falls back to their initials.
    @Default('') String avatarPath,
  }) = _AppSettings;

  factory AppSettings.fromJson(Map<String, dynamic> json) =>
      _$AppSettingsFromJson(json);

  factory AppSettings.initial() => const AppSettings();
}
