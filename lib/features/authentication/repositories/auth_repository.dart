import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../../core/services/biometric_service.dart';
import '../../../core/services/secure_storage_service.dart';

/// Data contract for app lock (PIN + biometrics).
abstract interface class AuthRepository {
  Future<bool> hasPin();
  Future<void> setPin(String pin);
  Future<bool> verifyPin(String pin);
  Future<void> clearPin();
  Future<bool> canUseBiometrics();
  Future<BiometricOutcome> authenticateBiometric({String? reason});
  Future<String> biometricLabel();
}

/// Local implementation backed by SecureStorage + Biometrics.
class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._storage, this._biometric);

  final SecureStorageService _storage;
  final BiometricService _biometric;

  static const _pinKey = 'pin_hash';
  static const _saltKey = 'pin_salt';

  @override
  Future<bool> hasPin() => _storage.contains(_pinKey);

  @override
  Future<void> setPin(String pin) async {
    final salt = _randomBytes(16);
    final hash = _hashPin(pin, salt);
    await _storage.writeBytes(_saltKey, salt);
    await _storage.writeBytes(_pinKey, hash);
  }

  @override
  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.readBytes(_saltKey);
    final hash = await _storage.readBytes(_pinKey);
    if (salt == null || hash == null) return false;
    final computed = _hashPin(pin, salt);
    return _constantTimeEquals(hash, computed);
  }

  @override
  Future<void> clearPin() async {
    await _storage.delete(_pinKey);
    await _storage.delete(_saltKey);
  }

  @override
  Future<bool> canUseBiometrics() => _biometric.isAvailable();

  @override
  Future<BiometricOutcome> authenticateBiometric({String? reason}) => _biometric
      .authenticate(reason: reason ?? 'Thibitisha ili kufungua Matumizi Leo');

  @override
  Future<String> biometricLabel() => _biometric.primaryBiometricLabel();

  Uint8List _hashPin(String pin, List<int> salt) {
    final digest = sha256.convert(<int>[...salt, ...utf8.encode(pin)]);
    return Uint8List.fromList(digest.bytes);
  }

  Uint8List _randomBytes(int length) {
    final random = DateTime.now().microsecondsSinceEpoch;
    final bytes = <int>[];
    var seed = random;
    for (var i = 0; i < length; i++) {
      seed = (seed * 1103515245 + 12345) & 0x7FFFFFFF;
      bytes.add(seed & 0xFF);
    }
    return Uint8List.fromList(bytes);
  }

  bool _constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
