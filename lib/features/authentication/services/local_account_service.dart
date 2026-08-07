import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../../core/providers/security_provider.dart';
import '../../../core/services/secure_storage_service.dart';

/// A locally registered account. Only a salted hash of the password is ever
/// stored — never the plaintext — and it lives in the device's secure storage.
class LocalAccount {
  const LocalAccount({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.currencyCode,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String currencyCode;
}

/// Message is always safe to show the user as-is.
class LocalAccountException implements Exception {
  const LocalAccountException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Owns on-device accounts. Sign-up and sign-in both happen here, offline,
/// with the password hidden behind a salted, iterated hash (PBKDF2-HMAC-SHA256)
/// — the same discipline the app already applies to the PIN.
class LocalAccountService {
  LocalAccountService(this._storage);

  static const _indexKey = 'accounts';
  static const _prefix = 'acc:';
  static const _iterations = 100000;

  final SecureStorageService _storage;

  static String _normalize(String email) => email.trim().toLowerCase();

  Future<bool> hasAccount(String email) =>
      _storage.contains('$_prefix${_normalize(email)}');

  Future<LocalAccount?> accountByEmail(String email) async {
    final json = await _storage.read('$_prefix${_normalize(email)}');
    if (json == null) return null;
    try {
      return _fromJson(jsonDecode(json) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// Registers an account and stores its salt + password hash. Throws
  /// [LocalAccountException] if the email is already taken.
  Future<LocalAccount> createAccount({
    required String firstName,
    required String lastName,
    required String email,
    String? phone,
    required String currencyCode,
    required String password,
  }) async {
    final normalized = _normalize(email);
    if (await hasAccount(normalized)) {
      throw const LocalAccountException('Barua pepe hii tayari ina akaunti.');
    }

    final account = LocalAccount(
      id: const Uuid().v4(),
      email: normalized,
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      currencyCode: currencyCode,
    );

    final salt = _randomBytes(16);
    final hash = _kdf(password, salt);

    await _storage.write(
      '$_prefix$normalized',
      jsonEncode(<String, dynamic>{
        'id': account.id,
        'email': account.email,
        'firstName': account.firstName,
        'lastName': account.lastName,
        'phone': account.phone,
        'currencyCode': account.currencyCode,
        'salt': base64Encode(salt),
        'hash': base64Encode(hash),
      }),
    );

    final list = await _emails();
    if (!list.contains(normalized)) {
      list.add(normalized);
      await _storage.write(_indexKey, jsonEncode(list));
    }
    return account;
  }

  /// False when the email has no local account or the password is wrong.
  Future<bool> verifyPassword({
    required String email,
    required String password,
  }) async {
    final json = await _storage.read('$_prefix${_normalize(email)}');
    if (json == null) return false;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      final salt = base64Decode(map['salt'] as String);
      final stored = base64Decode(map['hash'] as String);
      return _constantTimeEquals(stored, _kdf(password, salt));
    } catch (_) {
      return false;
    }
  }

  Future<List<String>> _emails() async {
    final raw = await _storage.read(_indexKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List<dynamic>).cast<String>();
    } catch (_) {
      return [];
    }
  }

  LocalAccount _fromJson(Map<String, dynamic> json) => LocalAccount(
    id: json['id'] as String,
    email: json['email'] as String,
    firstName: json['firstName'] as String,
    lastName: json['lastName'] as String,
    phone: json['phone'] as String?,
    currencyCode: json['currencyCode'] as String? ?? 'TZS',
  );

  /// PBKDF2-HMAC-SHA256 (single output block), implemented with the `crypto`
  /// package that is already a dependency. Stretches a password rather than
  /// hashing it once, slowing down any offline brute-force attempt.
  Uint8List _kdf(String password, List<int> salt) {
    final hmac = Hmac(sha256, utf8.encode(password));
    var u = hmac.convert([...salt, 0, 0, 0, 1]).bytes;
    final block = List<int>.from(u);
    for (var i = 1; i < _iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < block.length; j++) {
        block[j] ^= u[j];
      }
    }
    return Uint8List.fromList(block);
  }

  Uint8List _randomBytes(int length) {
    final rng = Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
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

final localAccountServiceProvider = Provider<LocalAccountService>(
  (ref) => LocalAccountService(ref.watch(secureStorageProvider)),
);