/// Cover images available behind the profile card on the Account screen.
///
/// Each entry is a `(key, label)` pair; the key is what gets persisted in
/// `AppSettings.profileBanner`, so it must stay stable once shipped.
class ProfileBanners {
  const ProfileBanners._();

  static const List<(String key, String label)> options = [
    ('banner1', 'Amber'),
    ('banner2', 'Forest'),
    ('banner3', 'Galaxy'),
    ('banner4', 'Ember'),
    ('banner5', 'Crimson'),
    ('banner6', 'Ocean'),
  ];

  static const String fallback = 'banner1';

  /// Asset path for [key], falling back to the first banner if an unknown key
  /// was persisted (e.g. by a future build that removed a banner).
  static String assetFor(String key) {
    final known = options.any((o) => o.$1 == key);
    return 'assets/banners/${known ? key : fallback}.png';
  }

  static String labelFor(String key) =>
      options.firstWhere((o) => o.$1 == key, orElse: () => options.first).$2;
}
