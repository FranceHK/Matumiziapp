import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/widgets/app_page.dart';
import '../../../core/widgets/pin_boxes.dart';
import '../../../core/widgets/pin_header.dart';
import '../../../core/widgets/pin_keypad.dart';
import '../../../core/widgets/unlock_method_selector.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../providers/auth_providers.dart';

/// First-time PIN setup (4 digits) + an unlock-method choice (PIN only,
/// fingerprint only or both).
class SetupPinScreen extends ConsumerStatefulWidget {
  const SetupPinScreen({super.key});

  static const String routePath = '/setup-pin';

  @override
  ConsumerState<SetupPinScreen> createState() => _SetupPinScreenState();
}

class _SetupPinScreenState extends ConsumerState<SetupPinScreen> {
  final _entered = <int>[];
  String? _firstPin;
  String _method = 'both';
  bool _canBiometric = false;

  @override
  void initState() {
    super.initState();
    _loadBiometricCapability();
  }

  Future<void> _loadBiometricCapability() async {
    final ok = await ref.read(authRepositoryProvider).canUseBiometrics();
    if (mounted) {
      setState(() {
        _canBiometric = ok;
        if (!ok) _method = 'pin';
      });
    }
  }

  Future<void> _onDigit(int digit) async {
    if (_entered.length >= 4) return;
    setState(() => _entered.add(digit));
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
    if (_entered.length < 4) return;

    final pin = _entered.join();
    if (_firstPin == null) {
      setState(() {
        _firstPin = pin;
        _entered.clear();
      });
      return;
    }

    if (_firstPin != pin) {
      setState(() {
        _firstPin = null;
        _entered.clear();
      });
      HapticFeedback.vibrate();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('PIN hazilingani — jaribu tena'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // PIN confirmed — persist the PIN and the chosen unlock method.
    await ref.read(authStateProvider.notifier).setPin(pin);
    await ref.read(settingsProvider.notifier).setAppLockEnabled(true);
    await ref.read(settingsProvider.notifier).setUnlockMethod(_method);
    await ref
        .read(settingsProvider.notifier)
        .setBiometricEnabled(_canBiometric && _method != 'pin');
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ufunguo wa app umewashwa'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.of(context).pop(true);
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
    final theme = Theme.of(context);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(userProfileProvider).value;
    final confirming = _firstPin != null;
    final hint = confirming
        ? 'Ingiza PIN ile ile tena kuthibitisha'
        : 'Weka PIN yako ya nambari 4';

    return AppPage(
      // AppPage scrolls by default; leaving that on would hand the scroll view
      // below an unbounded height and blow up with a red error screen.
      scrollable: false,
      padding: EdgeInsets.zero,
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
                subtitle: hint,
                avatarPath: settings.avatarPath,
                name: profile?.fullName ?? '',
              ),
              const SizedBox(height: 32),
              PinBoxes(length: 4, filledCount: _entered.length),
              const SizedBox(height: 34),
              PinKeypad(onDigit: _onDigit, onDelete: _onDelete),
              const SizedBox(height: 24),
              if (confirming && _canBiometric) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Njia ya kufungua app',
                    style: theme.textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                UnlockMethodSelector(
                  value: _method,
                  onChange: (m) => setState(() => _method = m),
                ),
                const SizedBox(height: 8),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
