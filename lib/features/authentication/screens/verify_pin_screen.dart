import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/widgets/pin_boxes.dart';
import '../../../core/widgets/pin_header.dart';
import '../../../core/widgets/pin_keypad.dart';
import '../../onboarding/providers/onboarding_providers.dart';

/// Full-screen PIN entry that simply returns the digits typed.
///
/// Used where the app needs to re-check the *existing* PIN (e.g. before
/// changing it) so that flow looks like every other PIN screen instead of a
/// bare text-field dialog.
class VerifyPinScreen extends ConsumerStatefulWidget {
  const VerifyPinScreen({super.key, required this.subtitle});

  final String subtitle;

  /// Pushes the screen and resolves to the 4 digits, or null if dismissed.
  static Future<String?> show(BuildContext context, String subtitle) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        fullscreenDialog: true,
        builder: (_) => VerifyPinScreen(subtitle: subtitle),
      ),
    );
  }

  @override
  ConsumerState<VerifyPinScreen> createState() => _VerifyPinScreenState();
}

class _VerifyPinScreenState extends ConsumerState<VerifyPinScreen> {
  final _entered = <int>[];

  void _onDigit(int digit) {
    if (_entered.length >= 4) return;
    setState(() => _entered.add(digit));
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
    if (_entered.length == 4) {
      final pin = _entered.join();
      // Let the last box fill in before the screen closes.
      Future<void>.delayed(const Duration(milliseconds: 140), () {
        if (mounted) Navigator.of(context).pop(pin);
      });
    }
  }

  void _onDelete() {
    if (_entered.isEmpty) return;
    setState(() => _entered.removeLast());
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(userProfileProvider).value;

    return Scaffold(
      backgroundColor: scheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                PinHeader(
                  title: profile?.firstName.isNotEmpty == true
                      ? profile!.firstName
                      : AppConfig.appName,
                  subtitle: widget.subtitle,
                  avatarPath: settings.avatarPath,
                  name: profile?.fullName ?? '',
                ),
                const SizedBox(height: 32),
                PinBoxes(length: 4, filledCount: _entered.length),
                const SizedBox(height: 34),
                PinKeypad(onDigit: _onDigit, onDelete: _onDelete),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
