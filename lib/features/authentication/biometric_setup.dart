import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers/settings_provider.dart';
import '../../core/widgets/dialogs.dart';
import 'providers/auth_providers.dart';

/// Shared "turn fingerprint unlock on/off" flow used by both the Security
/// screen and the Account screen.
///
/// Turning it **on** runs a real system prompt first: if the phone has no
/// enrolled fingerprint (or the sensor refuses), the setting stays off and the
/// user is told exactly why — instead of enabling a feature that then silently
/// fails at the lock screen.
Future<void> toggleBiometricUnlock(
  BuildContext context,
  WidgetRef ref, {
  required bool enable,
  String? currentMethod,
}) async {
  final controller = ref.read(settingsProvider.notifier);

  if (!enable) {
    await controller.setBiometricEnabled(false);
    if (currentMethod == 'biometric') await controller.setUnlockMethod('both');
    return;
  }

  final repo = ref.read(authRepositoryProvider);
  if (!await repo.canUseBiometrics()) {
    if (context.mounted) {
      await AppDialogs.showSnack(
        context,
        'Simu hii haina alama ya kidole iliyosajiliwa. Isajili kwenye '
        'mipangilio ya simu kwanza.',
        error: true,
      );
    }
    return;
  }

  final outcome = await repo.authenticateBiometric(
    reason: 'Thibitisha alama yako ili kuiwasha',
  );
  if (!outcome.ok) {
    if (context.mounted) {
      await AppDialogs.showSnack(
        context,
        outcome.message ?? 'Haikufanikiwa. Jaribu tena.',
        error: true,
      );
    }
    return;
  }

  await controller.setBiometricEnabled(true);
  if (context.mounted) {
    await AppDialogs.showSnack(context, 'Alama ya kidole imewashwa ✅');
  }
}
