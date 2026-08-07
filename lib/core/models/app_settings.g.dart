// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_settings.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppSettings _$AppSettingsFromJson(Map<String, dynamic> json) => _AppSettings(
  themeMode: json['themeMode'] as String? ?? 'system',
  locale: json['locale'] as String? ?? 'en',
  currencyCode: json['currencyCode'] as String? ?? 'USD',
  appLockEnabled: json['appLockEnabled'] as bool? ?? false,
  biometricEnabled: json['biometricEnabled'] as bool? ?? false,
  autoLockTimeoutSeconds:
      (json['autoLockTimeoutSeconds'] as num?)?.toInt() ?? 30,
  unlockMethod: json['unlockMethod'] as String? ?? 'both',
  notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
  soundEnabled: json['soundEnabled'] as bool? ?? true,
  defaultWalletId: json['defaultWalletId'] as String?,
  recordReminderEnabled: json['recordReminderEnabled'] as bool? ?? true,
  dailyReminderEnabled: json['dailyReminderEnabled'] as bool? ?? true,
  weeklySummaryEnabled: json['weeklySummaryEnabled'] as bool? ?? false,
  budgetAlertEnabled: json['budgetAlertEnabled'] as bool? ?? true,
  unlockSound: json['unlockSound'] as String? ?? 'sound1',
  profileBanner: json['profileBanner'] as String? ?? 'banner1',
  avatarPath: json['avatarPath'] as String? ?? '',
);

Map<String, dynamic> _$AppSettingsToJson(_AppSettings instance) =>
    <String, dynamic>{
      'themeMode': instance.themeMode,
      'locale': instance.locale,
      'currencyCode': instance.currencyCode,
      'appLockEnabled': instance.appLockEnabled,
      'biometricEnabled': instance.biometricEnabled,
      'autoLockTimeoutSeconds': instance.autoLockTimeoutSeconds,
      'unlockMethod': instance.unlockMethod,
      'notificationsEnabled': instance.notificationsEnabled,
      'soundEnabled': instance.soundEnabled,
      'defaultWalletId': instance.defaultWalletId,
      'recordReminderEnabled': instance.recordReminderEnabled,
      'dailyReminderEnabled': instance.dailyReminderEnabled,
      'weeklySummaryEnabled': instance.weeklySummaryEnabled,
      'budgetAlertEnabled': instance.budgetAlertEnabled,
      'unlockSound': instance.unlockSound,
      'profileBanner': instance.profileBanner,
      'avatarPath': instance.avatarPath,
    };
