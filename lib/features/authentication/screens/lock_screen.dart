import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lottie/lottie.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/settings_provider.dart';
import '../../../core/services/biometric_service.dart';
import '../../../core/services/sound_service.dart';
import '../../../core/utils/lottie_utils.dart';
import '../../../core/widgets/neumorphic_box.dart';
import '../../../core/widgets/pin_boxes.dart';
import '../../../core/widgets/pin_header.dart';
import '../../../core/widgets/pin_keypad.dart';
import '../../onboarding/providers/onboarding_providers.dart';
import '../providers/auth_providers.dart';

/// Full-screen neumorphic PIN pad lock.
///
/// Unlocks with a 4-digit PIN and/or the system biometric prompt, depending on
/// the chosen unlock method. A correct PIN plays a success animation + sound
/// before the app opens.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen>
    with TickerProviderStateMixin {
  final _pin = <int>[];
  bool _error = false;
  bool _busy = false;
  bool _success = false;
  bool _showPinPad = true;
  bool _promptInFlight = false;
  late final AnimationController _shake = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );
  late final AnimationController _successAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void initState() {
    super.initState();
    _maybePromptBiometric();
  }

  @override
  void dispose() {
    _shake.dispose();
    _successAnim.dispose();
    super.dispose();
  }

  bool get _wantsBiometric {
    final settings = ref.read(settingsProvider);
    return settings.biometricEnabled && settings.unlockMethod != 'pin';
  }

  Future<void> _maybePromptBiometric() async {
    if (!_wantsBiometric) return;
    final repo = ref.read(authRepositoryProvider);
    if (!await repo.canUseBiometrics()) return;
    if (mounted) {
      setState(() {
        _showPinPad = ref.read(settingsProvider).unlockMethod == 'both';
      });
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _authenticateBiometric();
    });
  }

  Future<void> _playUnlockSuccess(Future<void> Function() unlock) async {
    setState(() => _success = true);
    _successAnim.forward(from: 0);
    // A real asset — SystemSound.alert is silent on Android.
    unawaited(ref.read(soundServiceProvider).playUnlockSound());
    HapticFeedback.mediumImpact();
    await Future<void>.delayed(const Duration(milliseconds: 1250));
    if (!mounted) return;
    await unlock();
  }

  Future<void> _authenticateBiometric() async {
    // Guard against stacking prompts (auto-prompt on open + a manual tap on
    // the fingerprint button would otherwise queue two system dialogs).
    if (_success || _promptInFlight) return;
    _promptInFlight = true;
    final repo = ref.read(authRepositoryProvider);
    final BiometricOutcome outcome;
    try {
      outcome = await repo.authenticateBiometric();
    } finally {
      _promptInFlight = false;
    }
    if (!mounted) return;
    if (outcome.ok) {
      await _playUnlockSuccess(
        () async => ref.read(authStateProvider.notifier).markUnlocked(),
      );
    } else {
      _showBiometricFailed(outcome.message);
    }
  }

  void _showBiometricFailed(String? reason) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(reason ?? 'Alama ya mwili haikufanikiwa — ingiza PIN'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    if (mounted) setState(() => _showPinPad = true);
  }

  Future<void> _onDigit(int digit) async {
    if (_busy || _error || _success) return;
    setState(() => _pin.add(digit));
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
    if (_pin.length < 4) return;

    _busy = true;
    final pin = _pin.join();
    final ok = await ref.read(authRepositoryProvider).verifyPin(pin);
    if (!ok) {
      _busy = false;
      setState(() {
        _error = true;
        _pin.clear();
      });
      _shake.forward(from: 0);
      SystemSound.play(SystemSoundType.alert);
      HapticFeedback.vibrate();
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) setState(() => _error = false);
      });
      return;
    }

    await _playUnlockSuccess(
      () async => ref.read(authStateProvider.notifier).unlockWithPin(pin),
    );
  }

  void _onDelete() {
    if (_busy || _error || _success) return;
    if (_pin.isEmpty) return;
    setState(() => _pin.removeLast());
    SystemSound.play(SystemSoundType.click);
    HapticFeedback.selectionClick();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final settings = ref.watch(settingsProvider);
    final unlockMethod = settings.unlockMethod;
    final biometricOn = settings.biometricEnabled;
    final profile = ref.watch(userProfileProvider).value;
    // Offer the fingerprint key only when it can actually do something.
    final canUseFingerprint = biometricOn && unlockMethod != 'pin';

    return Scaffold(
      backgroundColor: scheme.surface,
      body: Stack(
        children: [
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 24,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PinHeader(
                      title: profile?.firstName.isNotEmpty == true
                          ? profile!.firstName
                          : AppConfig.appName,
                      subtitle: _success
                          ? 'Imefunguka!'
                          : 'Weka PIN yako ya nambari 4',
                      avatarPath: settings.avatarPath,
                      name: profile?.fullName ?? '',
                    ),
                    const SizedBox(height: 32),
                    AnimatedBuilder(
                      animation: _shake,
                      builder: (context, child) => Transform.translate(
                        offset: Offset(_shake.value * 18, 0),
                        child: child,
                      ),
                      child: PinBoxes(
                        length: 4,
                        filledCount: _pin.length,
                        error: _error,
                      ),
                    ),
                    const SizedBox(height: 34),
                    if (_showPinPad)
                      PinKeypad(
                        onDigit: _onDigit,
                        onDelete: _onDelete,
                        onBiometric: canUseFingerprint
                            ? _authenticateBiometric
                            : null,
                      )
                    else
                      _BiometricButton(
                        accent: scheme.primary,
                        onTap: _authenticateBiometric,
                      ),
                    const SizedBox(height: 12),
                    if (!_showPinPad && unlockMethod == 'biometric')
                      TextButton(
                        onPressed: () => setState(() => _showPinPad = true),
                        child: const Text('Ingiza PIN kwa njia nyingine'),
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (_success)
            _SuccessOverlay(animation: _successAnim, color: scheme.primary),
        ],
      ),
    );
  }
}

/// Raised fingerprint button used when fingerprint is the primary unlock.
class _BiometricButton extends StatelessWidget {
  const _BiometricButton({required this.onTap, required this.accent});

  final VoidCallback onTap;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return NeumorphicBox(
      onTap: onTap,
      shape: BoxShape.circle,
      width: 84,
      height: 84,
      padding: EdgeInsets.zero,
      depth: 8,
      child: Icon(Icons.fingerprint_rounded, color: accent, size: 46),
    );
  }
}

/// Full-screen success celebration built around the bundled Lottie
/// animation (`assets/success.lottie`), with the label fading in under it.
class _SuccessOverlay extends StatelessWidget {
  const _SuccessOverlay({required this.animation, required this.color});

  final Animation<double> animation;
  final Color color;

  /// Sub-interval helper so each element has its own timing/curve.
  double _stage(double start, double end, Curve curve) {
    final raw = ((animation.value - start) / (end - start)).clamp(0.0, 1.0);
    return curve.transform(raw);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final backdrop = _stage(0.0, 0.2, Curves.easeOut);
          final label = _stage(0.45, 0.78, Curves.easeOut);

          return Opacity(
            opacity: backdrop,
            child: Container(
              color: theme.colorScheme.surface.withValues(alpha: 0.95),
              alignment: Alignment.center,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 260,
                    height: 260,
                    child: Lottie.asset(
                      'assets/success.lottie',
                      decoder: dotLottieDecoder,
                      repeat: false,
                      fit: BoxFit.contain,
                      // If the file ever fails to decode, the unlock must
                      // still complete — fall back to a plain check.
                      errorBuilder: (context, error, stack) => Icon(
                        Icons.check_circle_rounded,
                        size: 140,
                        color: color,
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: label,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - label)),
                      child: Column(
                        children: [
                          Text(
                            'Imefunguka',
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Karibu tena 👋',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
