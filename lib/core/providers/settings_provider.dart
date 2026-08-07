import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../services/settings_service.dart';
import 'security_provider.dart';

/// Loads SharedPreferences once and exposes [SettingsService].
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Overridden in main()');
});

final settingsServiceProvider = Provider<SettingsService>(
  (ref) => SettingsService(ref.watch(sharedPreferencesProvider)),
);

/// Reactive settings state.
final settingsProvider = NotifierProvider<SettingsController, AppSettings>(
  SettingsController.new,
);

class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final settings = ref.watch(settingsServiceProvider).load();
    _loadPinConfigured();
    _loadCurrencyNames();
    return settings;
  }

  ThemeMode get themeMode => switch (state.themeMode) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => ThemeMode.system,
  };

  // Cached lookups for currency display names.
  Map<String, String> _currencyNames = const {};

  /// Whether a PIN has been configured in secure storage.
  bool pinConfigured = false;

  Future<void> _loadPinConfigured() async {
    pinConfigured = await ref.read(secureStorageProvider).contains('pin_hash');
  }

  void _loadCurrencyNames() {
    try {
      _currencyNames = const {
        'USD': 'US Dollar',
        'EUR': 'Euro',
        'GBP': 'British Pound',
        'NGN': 'Nigerian Naira',
        'GHS': 'Ghanaian Cedi',
        'KES': 'Kenyan Shilling',
        'TZS': 'Tanzanian Shilling',
        'UGX': 'Ugandan Shilling',
        'ZAR': 'South African Rand',
        'JPY': 'Japanese Yen',
        'CNY': 'Chinese Yuan',
        'INR': 'Indian Rupee',
      };
    } catch (_) {
      _currencyNames = const {};
    }
  }

  List<String> get availableCurrencies => _currencyNames.keys.toList();

  String currencyLabel(String code) => _currencyNames[code] ?? code;

  Future<void> _persist(AppSettings next) async {
    state = next;
    await ref.read(settingsServiceProvider).save(next);
  }

  Future<void> setThemeMode(String mode) =>
      _persist(state.copyWith(themeMode: mode));

  Future<void> setLocale(String locale) =>
      _persist(state.copyWith(locale: locale));

  Future<void> setCurrency(String code) =>
      _persist(state.copyWith(currencyCode: code));

  Future<void> setAppLockEnabled(bool value) =>
      _persist(state.copyWith(appLockEnabled: value));

  Future<void> setBiometricEnabled(bool value) =>
      _persist(state.copyWith(biometricEnabled: value));

  Future<void> setAutoLockTimeout(int seconds) =>
      _persist(state.copyWith(autoLockTimeoutSeconds: seconds));

  Future<void> setUnlockMethod(String method) =>
      _persist(state.copyWith(unlockMethod: method));

  Future<void> setNotificationsEnabled(bool value) =>
      _persist(state.copyWith(notificationsEnabled: value));

  Future<void> setSoundEnabled(bool value) =>
      _persist(state.copyWith(soundEnabled: value));

  Future<void> setDefaultWallet(String? id) =>
      _persist(state.copyWith(defaultWalletId: id));

  Future<void> setRecordReminderEnabled(bool value) =>
      _persist(state.copyWith(recordReminderEnabled: value));

  Future<void> setDailyReminderEnabled(bool value) =>
      _persist(state.copyWith(dailyReminderEnabled: value));

  Future<void> setWeeklySummaryEnabled(bool value) =>
      _persist(state.copyWith(weeklySummaryEnabled: value));

  Future<void> setBudgetAlertEnabled(bool value) =>
      _persist(state.copyWith(budgetAlertEnabled: value));

  Future<void> setUnlockSound(String name) =>
      _persist(state.copyWith(unlockSound: name));

  Future<void> setProfileBanner(String key) =>
      _persist(state.copyWith(profileBanner: key));

  /// Pass an empty string to clear the photo and fall back to initials.
  Future<void> setAvatarPath(String path) =>
      _persist(state.copyWith(avatarPath: path));

  Future<void> restore(AppSettings settings) => _persist(settings);
}
