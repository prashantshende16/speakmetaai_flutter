import '../../core/network/dio_client.dart';
import '../../core/storage/local_storage_service.dart';
import '../models/user_profile.dart';

class AuthResult {
  final String accessToken;
  final UserProfile user;

  const AuthResult({required this.accessToken, required this.user});

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      accessToken: json['access_token']?.toString() ?? '',
      user: UserProfile.fromJson((json['user'] as Map<String, dynamic>?) ?? {}),
    );
  }
}

class AuthRepository {
  final DioClient _client;
  final LocalStorageService _storage;

  AuthRepository(this._client, this._storage);

  Future<AuthResult> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/auth/register',
      data: {
        'name': name,
        'email': email,
        'password': password,
      },
    );
    final result = AuthResult.fromJson(response.data ?? {});
    await _storage.setAuthToken(result.accessToken);
    return result;
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final response = await _client.post<Map<String, dynamic>>(
      '/api/auth/login',
      data: {
        'email': email,
        'password': password,
      },
    );
    final result = AuthResult.fromJson(response.data ?? {});
    await _storage.setAuthToken(result.accessToken);
    return result;
  }

  Future<void> logout() async {
    try {
      await _client.post<Map<String, dynamic>>('/api/auth/logout');
    } catch (_) {
      // Clear local token even if server is unreachable.
    }
    await _storage.clearAuthToken();
  }
}
