/// In-memory session for the logged-in customer.
/// (Tokens are not persisted yet — no secure-storage plugin in this build.)
class AuthSession {
  AuthSession._();

  static String? accessToken;
  static String? refreshToken;
  static String? userId;
  static String? userName;
  static String? userPhone;
  static String? userEmail;

  static bool get isLoggedIn => accessToken != null;

  static void saveLogin({
    required String access,
    required String refresh,
    Map<String, dynamic>? user,
  }) {
    accessToken = access;
    refreshToken = refresh;
    if (user != null) updateUser(user);
  }

  static void updateUser(Map<String, dynamic> user) {
    userId = (user['id'] as String?) ?? userId;
    userName = (user['name'] as String?) ?? userName;
    userPhone = (user['phone'] as String?) ?? userPhone;
    userEmail = (user['email'] as String?) ?? userEmail;
  }

  static void clear() {
    accessToken = null;
    refreshToken = null;
    userId = null;
    userName = null;
    userPhone = null;
    userEmail = null;
  }
}
