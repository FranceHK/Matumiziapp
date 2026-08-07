import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/providers/security_provider.dart';
import '../../../core/services/secure_storage_service.dart';

/// What the server knows about a user's stored snapshot.
class BackupStatus {
  const BackupStatus({
    required this.exists,
    this.updatedAt,
    this.deviceName,
    this.sizeBytes,
  });

  final bool exists;
  final DateTime? updatedAt;
  final String? deviceName;
  final int? sizeBytes;

  static const BackupStatus none = BackupStatus(exists: false);

  factory BackupStatus.fromJson(Map<String, dynamic> json) {
    if (json['exists'] != true) return none;
    final raw = json['updatedAt'] as String?;
    return BackupStatus(
      exists: true,
      updatedAt: raw == null ? null : DateTime.tryParse(raw)?.toLocal(),
      deviceName: json['deviceName'] as String?,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt(),
    );
  }
}

/// Message is always safe to show the user as-is.
class BackupApiException implements Exception {
  const BackupApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Uploads and downloads the local snapshot. The server stores it opaquely;
/// all meaning lives in [BackupService].
class BackupApiService {
  BackupApiService(this._storage)
    : _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.authApiBaseUrl,
          connectTimeout: const Duration(seconds: 15),
          // A whole snapshot can take a moment on a slow connection.
          sendTimeout: const Duration(seconds: 60),
          receiveTimeout: const Duration(seconds: 60),
        ),
      );

  final Dio _dio;
  final SecureStorageService _storage;

  Future<Options> _auth() async {
    final token = await _storage.read('auth_token');
    if (token == null || token.isEmpty) {
      throw const BackupApiException(
        'Unahitaji kuingia kwenye akaunti yako kwanza.',
      );
    }
    return Options(headers: {'Authorization': 'Bearer $token'});
  }

  Future<BackupStatus> status() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/backup/status',
        options: await _auth(),
      );
      return BackupStatus.fromJson(response.data!);
    } on DioException catch (e) {
      throw BackupApiException(_message(e));
    }
  }

  Future<DateTime> upload(
    Map<String, dynamic> payload, {
    String? deviceName,
    required int schemaVersion,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/backup',
        data: {
          'payload': payload,
          'deviceName': deviceName,
          'schemaVersion': schemaVersion,
        },
        options: await _auth(),
      );
      return DateTime.parse(response.data!['updatedAt'] as String).toLocal();
    } on DioException catch (e) {
      throw BackupApiException(_message(e));
    }
  }

  /// Null when the account has never backed anything up.
  Future<Map<String, dynamic>?> download() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/api/backup',
        options: await _auth(),
      );
      final payload = response.data!['payload'];
      if (payload is Map) return Map<String, dynamic>.from(payload);
      return null;
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) return null;
      throw BackupApiException(_message(e));
    }
  }

  Future<void> delete() async {
    try {
      await _dio.delete<void>('/api/backup', options: await _auth());
    } on DioException catch (e) {
      throw BackupApiException(_message(e));
    }
  }

  String _message(DioException e) {
    final server = e.response?.data is Map
        ? (e.response?.data as Map)['error'] as String?
        : null;
    if (server != null) return server;
    // Naming the address makes a stale dev IP obvious instead of silent.
    return 'Imeshindwa kuunganisha na seva (${AppConfig.authApiBaseUrl}). '
        'Angalia mtandao wako.';
  }
}

final backupApiServiceProvider = Provider<BackupApiService>(
  (ref) => BackupApiService(ref.watch(secureStorageProvider)),
);
