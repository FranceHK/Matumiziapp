import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';

/// Typed persistence of [AppSettings] to `SharedPreferences`.
///
/// Kept as a thin data-access layer; reactivity is handled by the Riverpod
/// controller in `core/providers/settings_provider.dart`.
class SettingsService {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  static const _themeMode = 'settings.themeMode';
  static const _locale = 'settings.locale';
  static const _currency = 'settings.currencyCode';
  static const _appLock = 'settings.appLockEnabled';
  static const _biometric = 'settings.biometricEnabled';
  static const _autoLockTimeout = 'settings.autoLockTimeoutSeconds';
  static const _unlockMethod = 'settings.unlockMethod';
  static const _notifications = 'settings.notificationsEnabled';
  static const _sound = 'settings.soundEnabled';
  static const _defaultWallet = 'settings.defaultWalletId';
  static const _recordReminder = 'settings.recordReminderEnabled';
  static const _dailyReminder = 'settings.dailyReminderEnabled';
  static const _weeklySummary = 'settings.weeklySummaryEnabled';
  static const _budgetAlert = 'settings.budgetAlertEnabled';
  static const _unlockSound = 'settings.unlockSound';
  static const _profileBanner = 'settings.profileBanner';
  static const _avatarPath = 'settings.avatarPath';

  AppSettings load() {
    return AppSettings(
      themeMode: _prefs.getString(_themeMode) ?? 'system',
      locale: _prefs.getString(_locale) ?? 'en',
      currencyCode: _prefs.getString(_currency) ?? 'USD',
      appLockEnabled: _prefs.getBool(_appLock) ?? false,
      biometricEnabled: _prefs.getBool(_biometric) ?? false,
      autoLockTimeoutSeconds: _prefs.getInt(_autoLockTimeout) ?? 30,
      unlockMethod: _prefs.getString(_unlockMethod) ?? 'both',
      notificationsEnabled: _prefs.getBool(_notifications) ?? true,
      soundEnabled: _prefs.getBool(_sound) ?? true,
      defaultWalletId: _prefs.getString(_defaultWallet),
      recordReminderEnabled: _prefs.getBool(_recordReminder) ?? true,
      dailyReminderEnabled: _prefs.getBool(_dailyReminder) ?? true,
      weeklySummaryEnabled: _prefs.getBool(_weeklySummary) ?? false,
      budgetAlertEnabled: _prefs.getBool(_budgetAlert) ?? true,
      unlockSound: _prefs.getString(_unlockSound) ?? 'sound1',
      profileBanner: _prefs.getString(_profileBanner) ?? 'banner1',
      avatarPath: _prefs.getString(_avatarPath) ?? '',
    );
  }

  Future<void> save(AppSettings settings) async {
    await _prefs.setString(_themeMode, settings.themeMode);
    await _prefs.setString(_locale, settings.locale);
    await _prefs.setString(_currency, settings.currencyCode);
    await _prefs.setBool(_appLock, settings.appLockEnabled);
    await _prefs.setBool(_biometric, settings.biometricEnabled);
    await _prefs.setInt(_autoLockTimeout, settings.autoLockTimeoutSeconds);
    await _prefs.setString(_unlockMethod, settings.unlockMethod);
    await _prefs.setBool(_notifications, settings.notificationsEnabled);
    await _prefs.setBool(_sound, settings.soundEnabled);
    await _prefs.setBool(_recordReminder, settings.recordReminderEnabled);
    await _prefs.setBool(_dailyReminder, settings.dailyReminderEnabled);
    await _prefs.setBool(_weeklySummary, settings.weeklySummaryEnabled);
    await _prefs.setBool(_budgetAlert, settings.budgetAlertEnabled);
    await _prefs.setString(_unlockSound, settings.unlockSound);
    await _prefs.setString(_profileBanner, settings.profileBanner);
    await _prefs.setString(_avatarPath, settings.avatarPath);
    if (settings.defaultWalletId != null) {
      await _prefs.setString(_defaultWallet, settings.defaultWalletId!);
    } else {
      await _prefs.remove(_defaultWallet);
    }
  }

  /// Exports settings as JSON (used by backup).
  Future<String> exportJson() async => jsonEncode(load().toJson());

  /// Replaces settings from a JSON backup payload.
  Future<void> importJson(String json) async {
    try {
      final settings = AppSettings.fromJson(
        jsonDecode(json) as Map<String, dynamic>,
      );
      await save(settings);
    } catch (_) {
      rethrow;
    }
  }
}
