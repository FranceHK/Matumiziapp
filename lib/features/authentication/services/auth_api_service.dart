import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';

/// Thrown for both validation errors returned by the backend (e.g. "email
/// already registered") and network failures — [message] is always safe to
/// show directly to the user.
class AuthApiException implements Exception {
  const AuthApiException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Account returned by the auth API after a successful signup/login.
class AuthResult {
  const AuthResult({
    required this.token,
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.phone,
    required this.currencyCode,
  });

  final String token;
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String? phone;
  final String currencyCode;

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return AuthResult(
      token: json['token'] as String,
      id: user['id'] as String,
      email: user['email'] as String,
      firstName: user['firstName'] as String,
      lastName: user['lastName'] as String,
      phone: user['phone'] as String?,
      currencyCode: (user['currencyCode'] as String?) ?? 'TZS',
    );
  }
}

/// Talks to the small backend in /backend — the Flutter app never contacts
/// Postgres directly (see AppConfig.authApiBaseUrl for why).
class AuthApiService {
  AuthApiService()
    : _dio = Dio(
        BaseOptions(
          baseUrl: AppConfig.authApiBaseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

  final Dio _dio;

  Future<AuthResult> signup({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    String? phone,
    required String currencyCode,
  }) => _post('/api/auth/signup', {
    'email': email,
    'password': password,
    'firstName': firstName,
    'lastName': lastName,
    'phone': phone,
    'currencyCode': currencyCode,
  });

  Future<AuthResult> login({required String email, required String password}) =>
      _post('/api/auth/login', {'email': email, 'password': password});

  Future<AuthResult> _post(String path, Map<String, dynamic> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return AuthResult.fromJson(response.data!);
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? (e.response?.data as Map)['error'] as String?
          : null;
      if (serverMessage != null) throw AuthApiException(serverMessage);
      // Naming the address turns "signup just fails" into something the
      // developer can act on — a stale LAN IP is the usual cause.
      throw AuthApiException(
        'Imeshindwa kuunganisha na seva (${AppConfig.authApiBaseUrl}). '
        'Hakikisha simu na kompyuta ziko kwenye mtandao mmoja wa WiFi '
        'na kwamba backend inafanya kazi.',
      );
    }
  }
}

final authApiServiceProvider = Provider<AuthApiService>(
  (ref) => AuthApiService(),
);
