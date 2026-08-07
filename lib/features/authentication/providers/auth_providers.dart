import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers/security_provider.dart';
import '../repositories/auth_repository.dart';

class AuthState {
  const AuthState({this.pinConfigured = false, this.locked = false});

  final bool pinConfigured;
  final bool locked;

  AuthState copyWith({bool? pinConfigured, bool? locked}) => AuthState(
    pinConfigured: pinConfigured ?? this.pinConfigured,
    locked: locked ?? this.locked,
  );

  @override
  bool operator ==(Object other) =>
      other is AuthState &&
      other.pinConfigured == pinConfigured &&
      other.locked == locked;

  @override
  int get hashCode => Object.hash(pinConfigured, locked);
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => LocalAuthRepository(
    ref.watch(secureStorageProvider),
    ref.watch(biometricServiceProvider),
  ),
);

final authStateProvider = NotifierProvider<AuthNotifier, AuthState>(
  AuthNotifier.new,
);

class AuthNotifier extends Notifier<AuthState> {
  @override
  AuthState build() {
    _init();
    return const AuthState();
  }

  Future<void> _init() async {
    final repo = ref.read(authRepositoryProvider);
    final hasPin = await repo.hasPin();
    state = state.copyWith(pinConfigured: hasPin, locked: hasPin);
  }

  Future<bool> unlockWithPin(String pin) async {
    final ok = await ref.read(authRepositoryProvider).verifyPin(pin);
    if (ok) {
      state = state.copyWith(locked: false);
    }
    return ok;
  }

  /// Flips the app to unlocked after the caller has *already* authenticated.
  ///
  /// The lock screen shows the biometric prompt itself (so it can surface the
  /// failure reason), so this must not prompt again — doing so asked the user
  /// for their fingerprint twice in a row.
  void markUnlocked() => state = state.copyWith(locked: false);

  Future<void> setPin(String pin) async {
    await ref.read(authRepositoryProvider).setPin(pin);
    state = state.copyWith(pinConfigured: true);
  }

  Future<void> disablePin() async {
    await ref.read(authRepositoryProvider).clearPin();
    state = state.copyWith(pinConfigured: false, locked: false);
  }

  void lock() => state = state.copyWith(locked: true);
}
