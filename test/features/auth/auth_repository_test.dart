import 'package:flutter_test/flutter_test.dart';
import 'package:laundry_on_demand/core/auth_session.dart';
import 'package:laundry_on_demand/features/auth/data/repositories/auth_repository.dart';

import '../../support/test_api_client.dart';

void main() {
  test('verifying an OTP saves the session', () async {
    addTearDown(AuthSession.clear);
    final client = TestApiClient({
      'accessToken': 'access',
      'refreshToken': 'refresh',
      'user': {'name': 'Sam'}
    });
    final user =
        await AuthRepository(client).verifyOtp('+201234567890', '123456');
    expect(client.request, 'POST /auth/phone/verify');
    expect(client.body, {'phone': '+201234567890', 'code': '123456'});
    expect(user['name'], 'Sam');
    expect(AuthSession.accessToken, 'access');
    expect(AuthSession.refreshToken, 'refresh');
  });
}
