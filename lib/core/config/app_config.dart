/// App metadata and build configuration.
abstract final class AppConfig {
  static const String appName = 'Matumizi Leo';
  static const String appVersion = '1.2.0';
  static const String supportEmail = 'matumizi6@gmail.com';

  /// Contact phone number, also used for the WhatsApp deep link.
  static const String contactPhone = '+255758285354';

  /// Local database file name (Drift).
  static const String databaseName = 'smartspend.db';

  /// Secure storage keys namespace.
  static const String securePrefix = 'smartspend_';

  /// Whether crash/network reporting is enabled.
  static const bool analyticsEnabled = false;
}
