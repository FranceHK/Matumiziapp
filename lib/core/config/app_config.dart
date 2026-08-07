/// App metadata and build configuration.
abstract final class AppConfig {
  static const String appName = 'Smart Spend';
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

  /// Base URL of the account signup/login API (see /backend).
  ///
  /// This is a dev-time LAN address: the phone and the machine running the
  /// backend must share a WiFi network. The router hands out a new IP from
  /// time to time, which silently breaks sign-up — so it can be overridden at
  /// build time without editing this file:
  ///
  ///     flutter run --dart-define=AUTH_API_BASE_URL=http://192.168.1.34:4000
  ///
  /// Replace the default once the backend has a real HTTPS deployment.
  static const String authApiBaseUrl = String.fromEnvironment(
    'AUTH_API_BASE_URL',
    defaultValue: 'http://192.168.1.34:4000',
  );
}
