import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/dialogs.dart';

/// Helpers for launching `tel:`/WhatsApp/`mailto:` links from Settings, with
/// a friendly snackbar fallback when the destination app isn't available.
abstract final class LaunchUtils {
  static Future<void> _launch(BuildContext context, Uri uri) async {
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      await AppDialogs.showSnack(context, 'Imeshindwa kufungua', error: true);
    }
  }

  static Future<void> call(BuildContext context, String phone) =>
      _launch(context, Uri(scheme: 'tel', path: phone));

  static Future<void> whatsApp(BuildContext context, String phone) {
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    return _launch(context, Uri.parse('https://wa.me/$digits'));
  }

  static Future<void> email(BuildContext context, String address) =>
      _launch(context, Uri(scheme: 'mailto', path: address));

  /// Shown for links that don't have a real destination configured yet
  /// (e.g. Instagram/TikTok handles).
  static Future<void> notConfigured(BuildContext context) =>
      AppDialogs.showSnack(context, 'Bado haijawekwa');
}
