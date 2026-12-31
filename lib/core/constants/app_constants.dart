/// Backend base URL for the `loundry-api` (Express + Prisma + PostgreSQL).
/// Android emulator: http://10.0.2.2:3000/api (default)
/// Real phone (same Wi-Fi): build/run with
///   --dart-define=API_BASE_URL=http://<your-PC-LAN-IP>:3000/api
class AppConstants {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api',
  );

  static const String appName = 'Laundry On Demand';
  static const String currency = '\$';
}
