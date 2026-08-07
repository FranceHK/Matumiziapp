import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/biometric_service.dart';
import '../services/secure_storage_service.dart';

/// Single [SecureStorageService] instance.
final secureStorageProvider = Provider<SecureStorageService>((ref) {
  final service = SecureStorageService();
  ref.onDispose(service.wipe);
  return service;
});

/// Single [BiometricService] instance.
final biometricServiceProvider = Provider<BiometricService>(
  (ref) => BiometricService(),
);
