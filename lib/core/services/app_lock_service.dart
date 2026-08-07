import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_provider.dart';
import '../../features/authentication/providers/auth_providers.dart';

/// Wraps the whole app and automatically locks it when the user is idle for
/// [AppSettings.autoLockTimeoutSeconds], or returns from the background after
/// the same timeout. A timeout of `0` disables auto-lock (the app still locks
/// on a fresh launch whenever a PIN exists).
///
/// The idle timer is reset on every touch; it is also cancelled while a system
/// dialog (like the biometric prompt) is in front so it can never lock the app
/// mid-authentication.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  Timer? _idleTimer;
  DateTime? _pausedAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _scheduleIdleTimer();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _idleTimer?.cancel();
    super.dispose();
  }

  bool get _autoLockActive {
    final settings = ref.read(settingsProvider);
    return settings.appLockEnabled &&
        settings.autoLockTimeoutSeconds > 0 &&
        ref.read(authStateProvider).pinConfigured;
  }

  void _scheduleIdleTimer() {
    _idleTimer?.cancel();
    if (!_autoLockActive) return;
    if (ref.read(authStateProvider).locked) return;
    final seconds = ref.read(settingsProvider).autoLockTimeoutSeconds;
    _idleTimer = Timer(Duration(seconds: seconds), () {
      if (mounted) ref.read(authStateProvider.notifier).lock();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final active = _autoLockActive;
    switch (state) {
      case AppLifecycleState.inactive:
        // System dialog (e.g. biometric prompt) is in front — never lock now.
        _idleTimer?.cancel();
      case AppLifecycleState.paused:
        _pausedAt = DateTime.now();
        _idleTimer?.cancel();
      case AppLifecycleState.resumed:
        final pausedAt = _pausedAt;
        _pausedAt = null;
        if (active &&
            pausedAt != null &&
            DateTime.now().difference(pausedAt).inSeconds >=
                ref.read(settingsProvider).autoLockTimeoutSeconds) {
          ref.read(authStateProvider.notifier).lock();
        }
        _scheduleIdleTimer();
      case AppLifecycleState.detached:
      case AppLifecycleState.hidden:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Re-arm the timer whenever lock settings or the lock state change.
    ref.listen(settingsProvider, (_, __) => _scheduleIdleTimer());
    ref.listen(authStateProvider, (_, __) => _scheduleIdleTimer());
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _scheduleIdleTimer(),
      child: widget.child,
    );
  }
}
