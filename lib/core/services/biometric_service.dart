import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';

/// Outcome of a biometric prompt. Carries a user-facing [message] when the
/// attempt did not succeed, so the UI can explain *why* instead of silently
/// showing a generic failure.
class BiometricOutcome {
  const BiometricOutcome.success() : ok = true, message = null;
  const BiometricOutcome.failure(this.message) : ok = false;

  final bool ok;
  final String? message;
}

/// Wrapper around [LocalAuthentication] (fingerprint / face unlock).
class BiometricService {
  BiometricService({LocalAuthentication? auth})
    : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  /// Whether the device has biometric hardware and it is enrolled.
  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      if (!canCheck) return false;
      final enrolled = await _auth.isDeviceSupported();
      final types = await _auth.getAvailableBiometrics();
      return enrolled && types.isNotEmpty;
    } on LocalAuthException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  /// Available biometric types (for display, e.g. "Face ID" vs "Fingerprint").
  Future<List<BiometricType>> availableTypes() async {
    try {
      return await _auth.getAvailableBiometrics();
    } on LocalAuthException {
      return const [];
    } on PlatformException {
      return const [];
    }
  }

  /// Prompts the system fingerprint/face dialog.
  ///
  /// Failures are mapped to a Swahili explanation rather than swallowed, so
  /// problems like "no fingerprint enrolled on this phone" are visible to the
  /// user instead of looking like the feature is simply broken.
  Future<BiometricOutcome> authenticate({
    String reason = 'Thibitisha ili kufungua Matumizi Leo',
  }) async {
    try {
      final ok = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: true,
        sensitiveTransaction: true,
        persistAcrossBackgrounding: true,
      );
      return ok
          ? const BiometricOutcome.success()
          : const BiometricOutcome.failure(
              'Alama haikutambuliwa. Jaribu tena.',
            );
    } on LocalAuthException catch (e) {
      return BiometricOutcome.failure(_messageFor(e));
    } on PlatformException catch (e) {
      return BiometricOutcome.failure(
        'Alama ya mwili imeshindikana (${e.code}).',
      );
    }
  }

  String _messageFor(LocalAuthException e) => switch (e.code) {
    LocalAuthExceptionCode.noBiometricsEnrolled =>
      'Hujasajili alama ya kidole kwenye simu. Nenda Settings → Security '
          'ujisajili kwanza.',
    LocalAuthExceptionCode.noBiometricHardware =>
      'Simu hii haina kihisi cha alama ya kidole.',
    LocalAuthExceptionCode.biometricHardwareTemporarilyUnavailable =>
      'Kihisi cha alama hakipatikani kwa sasa. Jaribu tena baadaye.',
    LocalAuthExceptionCode.noCredentialsSet =>
      'Hujaweka ulinzi wowote kwenye simu (PIN/pattern). Uweke kwanza kwenye '
          'mipangilio ya simu.',
    LocalAuthExceptionCode.temporaryLockout =>
      'Umejaribu mara nyingi mfululizo. Subiri kidogo kisha ujaribu tena.',
    LocalAuthExceptionCode.biometricLockout =>
      'Alama imefungwa. Fungua simu kwa PIN yake kwanza, kisha urudi hapa.',
    LocalAuthExceptionCode.userCanceled ||
    LocalAuthExceptionCode.systemCanceled => 'Umeghairi.',
    LocalAuthExceptionCode.userRequestedFallback => 'Tumia PIN badala yake.',
    LocalAuthExceptionCode.timeout => 'Muda umeisha. Jaribu tena.',
    LocalAuthExceptionCode.uiUnavailable =>
      'Alama ya mwili haikuweza kufunguka kwenye skrini hii.',
    _ =>
      e.description?.isNotEmpty == true
          ? e.description!
          : 'Alama ya mwili imeshindikana. Jaribu tena.',
  };

  /// Human readable name of the primary biometric, if any.
  Future<String> primaryBiometricLabel() async {
    final types = await availableTypes();
    if (types.contains(BiometricType.face)) return 'Face ID';
    if (types.contains(BiometricType.strong) ||
        types.contains(BiometricType.fingerprint)) {
      return 'Alama ya kidole';
    }
    if (types.contains(BiometricType.weak)) return 'Alama ya mwili';
    return 'Alama ya mwili';
  }
}
