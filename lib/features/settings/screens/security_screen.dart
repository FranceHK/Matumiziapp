import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../../../core/services/sound_service.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/dialogs.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/unlock_method_selector.dart';
import '../../authentication/biometric_setup.dart';
import '../../authentication/providers/auth_providers.dart';
import '../../authentication/screens/setup_pin_screen.dart';
import '../../authentication/screens/verify_pin_screen.dart';
import '../widgets/settings_tile.dart';

class SecurityScreen extends ConsumerWidget {
  const SecurityScreen({super.key});

  static const String routePath = '/settings/security';

  static const _timeoutOptions = [
    (seconds: 10, label: 'Sekunde 10'),
    (seconds: 30, label: 'Sekunde 30'),
    (seconds: 60, label: 'Dakika 1'),
    (seconds: 300, label: 'Dakika 5'),
    (seconds: 900, label: 'Dakika 15'),
    (seconds: 1800, label: 'Dakika 30'),
    (seconds: 0, label: 'Kamwe'),
  ];

  String _timeoutLabel(int seconds) {
    if (seconds <= 0) return 'Kamwe';
    if (seconds < 60) return 'Sekunde $seconds';
    final minutes = seconds / 60;
    if (minutes < 60) {
      return minutes % 1 == 0 ? 'Dakika ${minutes.round()}' : 'Dakika $minutes';
    }
    final hours = minutes / 60;
    return hours % 1 == 0 ? 'Saa ${hours.round()}' : 'Saa $hours';
  }

  Future<void> _changePin(
    BuildContext context,
    WidgetRef ref,
    bool pinConfigured,
  ) async {
    final notifier = ref.read(authStateProvider.notifier);
    if (!pinConfigured) {
      if (!context.mounted) return;
      final ok = await context.push<bool>(SetupPinScreen.routePath);
      if (ok == true && context.mounted) {
        await AppDialogs.showSnack(context, 'PIN imewekwa');
      }
      return;
    }
    final current = await _promptPin(context, 'Weka PIN ya sasa');
    if (current == null) return;
    final verified = await notifier.unlockWithPin(current);
    if (!verified) {
      if (context.mounted) {
        await AppDialogs.showSnack(context, 'PIN si sahihi', error: true);
      }
      return;
    }
    if (!context.mounted) return;
    final ok = await context.push<bool>(SetupPinScreen.routePath);
    if (ok == true && context.mounted) {
      await AppDialogs.showSnack(context, 'PIN imesasishwa');
    }
  }

  Future<void> _disableLock(BuildContext context, WidgetRef ref) async {
    final confirmed = await AppDialogs.confirm(
      context,
      title: 'Zima ufunguo wa app?',
      message: 'PIN itaondolewa na app itabaki imefunguka.',
      confirmLabel: 'Zima',
      destructive: true,
    );
    if (confirmed != true) return;
    await ref.read(authStateProvider.notifier).disablePin();
    await ref.read(settingsProvider.notifier).setAppLockEnabled(false);
    if (context.mounted) {
      await AppDialogs.showSnack(context, 'Ufunguo umezimwa');
    }
  }

  Future<void> _pickTimeout(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final controller = ref.read(settingsProvider.notifier);
    final selected = await showModalBottomSheet<int>(
      context: context,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Ji-lock baada ya muda gani',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            const Divider(height: 1),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (final option in _timeoutOptions)
                    ListTile(
                      title: Text(option.label),
                      trailing: current == option.seconds
                          ? Icon(
                              Icons.check_circle,
                              color: Theme.of(context).colorScheme.primary,
                            )
                          : null,
                      onTap: () => Navigator.pop(context, option.seconds),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) await controller.setAutoLockTimeout(selected);
  }

  Future<void> _pickUnlockSound(BuildContext context, WidgetRef ref) async {
    final sound = ref.read(soundServiceProvider);
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (context) => _UnlockSoundSheet(),
    );
    await sound.stop();
  }

  Future<String?> _promptPin(BuildContext context, String subtitle) =>
      VerifyPinScreen.show(context, subtitle);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final settings = ref.watch(settingsProvider);
    final pinConfigured = authState.pinConfigured;
    final timeout = settings.autoLockTimeoutSeconds;
    final method = settings.unlockMethod;

    return AppPage(
      appBar: AppBar(title: const Text('Usalama')),
      children: [
        const SizedBox(height: 4),
        SectionHeader(
          title: pinConfigured ? 'Ufunguo wa App' : 'Weka ufunguo wa App',
          subtitle: pinConfigured
              ? 'Linda Matumizi Leo kwa PIN ya namba 4'
              : 'Weka PIN kulinda data yako',
        ),
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.lock_outline_rounded,
                title: pinConfigured ? 'Badilisha PIN' : 'Weka PIN',
                subtitle: 'Namba 4 za kufungua app',
                onTap: () => _changePin(context, ref, pinConfigured),
              ),
              if (pinConfigured)
                SettingsTile(
                  icon: Icons.delete_outline_rounded,
                  title: 'Zima ufunguo wa app',
                  subtitle: 'Ondoa PIN',
                  isDestructive: true,
                  onTap: () => _disableLock(context, ref),
                ),
            ],
          ),
        ),
        if (pinConfigured) ...[
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Njia ya kufungua',
            subtitle: 'PIN pekee, alama ya mwili, au zote mbili',
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                  child: UnlockMethodSelector(
                    value: method,
                    onChange: (m) =>
                        ref.read(settingsProvider.notifier).setUnlockMethod(m),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          SectionHeader(
            title: 'Ji-lock kiotomatiki',
            subtitle: 'App ijifunge yenyewe baada ya muda wa utulivu',
          ),
          const SizedBox(height: 8),
          AppCard(
            child: Column(
              children: [
                SettingsTile(
                  icon: Icons.timer_outlined,
                  title: 'Baada ya muda wa',
                  subtitle: _timeoutLabel(timeout),
                  onTap: () => _pickTimeout(context, ref, timeout),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Alama za mwili',
          subtitle: 'Fungua haraka kwa alama ya kidole / uso',
        ),
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.fingerprint_rounded,
                title: 'Fungua kwa alama ya mwili',
                subtitle: settings.biometricEnabled ? 'Imewashwa' : 'Imezimwa',
                trailing: Switch(
                  value: settings.biometricEnabled && pinConfigured,
                  onChanged: pinConfigured
                      ? (v) => toggleBiometricUnlock(
                          context,
                          ref,
                          enable: v,
                          currentMethod: method,
                        )
                      : null,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        SectionHeader(
          title: 'Sauti ya kufungua',
          subtitle: 'Sauti inayolia app inapofunguka',
        ),
        const SizedBox(height: 8),
        AppCard(
          child: Column(
            children: [
              SettingsTile(
                icon: Icons.music_note_rounded,
                title: 'Chagua sauti',
                subtitle: UnlockSounds.labelFor(settings.unlockSound),
                onTap: () => _pickUnlockSound(context, ref),
              ),
              SettingsTile(
                icon: Icons.volume_up_outlined,
                title: 'Sauti',
                subtitle: settings.soundEnabled ? 'Imewashwa' : 'Imezimwa',
                trailing: Switch(
                  value: settings.soundEnabled,
                  onChanged: ref
                      .read(settingsProvider.notifier)
                      .setSoundEnabled,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 32),
      ],
    );
  }
}

/// Sound picker: tapping a row previews it immediately and selects it.
class _UnlockSoundSheet extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(settingsProvider).unlockSound;
    final sound = ref.read(soundServiceProvider);
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: Text(
              'Chagua sauti ya kufungua',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text('Bonyeza kuisikiliza na kuichagua'),
          ),
          const Divider(height: 1),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              children: [
                for (final option in UnlockSounds.options)
                  ListTile(
                    leading: Icon(
                      option.key == selected
                          ? Icons.play_circle_rounded
                          : Icons.play_circle_outline_rounded,
                      color: option.key == selected
                          ? scheme.primary
                          : scheme.onSurfaceVariant,
                    ),
                    title: Text(option.label),
                    trailing: option.key == selected
                        ? Icon(Icons.check_circle, color: scheme.primary)
                        : null,
                    onTap: () async {
                      await ref
                          .read(settingsProvider.notifier)
                          .setUnlockSound(option.key);
                      await sound.play(option.file);
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
