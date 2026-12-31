import '../../../../core/network/api_client.dart';
import '../../../../core/auth_session.dart';

class AuthRepository {
  const AuthRepository(this._client);
  final ApiClient _client;
  static final instance = AuthRepository(ApiClient.instance);

  void _saveSession(Map<String, dynamic> data) {
    final access = data['accessToken'] as String?;
    final refresh = data['refreshToken'] as String?;
    if (access != null && refresh != null) {
      AuthSession.saveLogin(
        access: access,
        refresh: refresh,
        user: data['user'] as Map<String, dynamic>?,
      );
    }
  }

  Future<void> requestOtp(String phone) async {
    await _client.post('/auth/phone/request-otp', data: {'phone': phone});
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    final data = await _client
        .post('/auth/phone/verify', data: {'phone': phone, 'code': code});
    _saveSession(data);
    return (data['user'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final data = await _client.post('/auth/register', data: {
      'name': name,
      'phone': phone,
      'email': email,
      'password': password,
    });
    _saveSession(data);
    return (data['user'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> fetchMe() async {
    final userId = AuthSession.userId;
    if (userId == null) {
      throw ApiException('Not logged in');
    }
    final data = await _client.get('/auth/$userId');
    final user = (data['user'] as Map<String, dynamic>?) ?? {};
    AuthSession.updateUser(user);
    return user;
  }

  Future<void> logout() async {
    try {
      await _client.post('/auth/logout');
    } catch (_) {
      // Best effort — clear local session regardless.
    }
    AuthSession.clear();
  }
}
