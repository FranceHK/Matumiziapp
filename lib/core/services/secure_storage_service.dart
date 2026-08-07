import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../config/app_config.dart';

/// Wrapper around [FlutterSecureStorage] for all secrets.
///
/// Keys are namespaced with [AppConfig.securePrefix]. All values are stored
/// base64 so binary data (e.g. SHA-256 digests) round-trips safely.
class SecureStorageService {
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;

  String _key(String key) => '${AppConfig.securePrefix}$key';

  Future<String?> read(String key) async => _storage.read(key: _key(key));

  Future<Uint8List?> readBytes(String key) async {
    final raw = await read(key);
    if (raw == null) return null;
    return base64Decode(raw);
  }

  Future<void> write(String key, String value) =>
      _storage.write(key: _key(key), value: value);

  Future<void> writeBytes(String key, Uint8List value) =>
      write(key, base64Encode(value));

  Future<void> delete(String key) => _storage.delete(key: _key(key));

  Future<bool> contains(String key) async =>
      await _storage.read(key: _key(key)) != null;

  Future<void> wipe() async {
    final all = await _storage.readAll();
    for (final key in all.keys) {
      await _storage.delete(key: key);
    }
  }
}
