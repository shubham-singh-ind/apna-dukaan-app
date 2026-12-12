import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/providers.dart';
import '../domain/owner.dart';

class LoginResult {
  const LoginResult(this.token, this.owner);
  final String token;
  final Owner owner;
}

/// `/api/v1/owner/auth/*` and `/api/v1/owner/me*`. See the backend's docs/API.md.
class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<LoginResult> login(String username, String password) async {
    final data = await _api.post(
      '/owner/auth/login',
      body: {'username': username.trim(), 'password': password},
      skipAuth: true, // 401 here = wrong password, not "session expired"
    ) as Map<String, dynamic>;
    return LoginResult(data['token'] as String, Owner.fromJson(data['owner'] as Map<String, dynamic>));
  }

  Future<Owner> me() async => Owner.fromJson(await _api.get('/owner/me') as Map<String, dynamic>);

  /// Returns the new token (other devices are signed out).
  Future<String> changePassword(String currentPassword, String newPassword) async {
    final data = await _api.post(
      '/owner/me/password',
      body: {'currentPassword': currentPassword, 'newPassword': newPassword},
    ) as Map<String, dynamic>;
    return data['token'] as String;
  }
}

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
