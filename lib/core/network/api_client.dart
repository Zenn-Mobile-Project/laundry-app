import 'package:dio/dio.dart';

import '../auth_session.dart';
import '../constants/app_constants.dart';
import '../../features/booking/data/models/booking_data.dart';
import '../../features/services/data/models/service_model.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.isNetworkError = false});

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// Thin Dio client for the loundry-api backend.
/// Screens catch [ApiException]; `isNetworkError` distinguishes
/// "server unreachable" (fall back to local demo behaviour) from
/// real API rejections (show the server message).
class ApiClient {
  ApiClient._() {
    _dio = _createDio();
  }

  static final ApiClient instance = ApiClient._();

  late final Dio _dio;

  Dio _createDio() {
    return Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 20),
        contentType: 'application/json',
      ),
    )..interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = AuthSession.accessToken;
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    )..interceptors.add(
      QueuedInterceptorsWrapper(
        onError: (e, handler) async {
          final request = e.requestOptions;
          final isAuthCall = request.path.contains('/auth/');
          final alreadyRetried = request.extra['retried'] == true;
          if (e.response?.statusCode != 401 ||
              isAuthCall ||
              alreadyRetried ||
              AuthSession.refreshToken == null) {
            return handler.next(e);
          }
          try {
            final refreshDio = Dio(
              BaseOptions(
                baseUrl: AppConstants.baseUrl,
                connectTimeout: const Duration(seconds: 10),
                receiveTimeout: const Duration(seconds: 20),
                contentType: 'application/json',
              ),
            );
            final res = await refreshDio.post(
              '/auth/refresh',
              data: {'refreshToken': AuthSession.refreshToken},
            );
            final data = res.data as Map<String, dynamic>;
            AuthSession.accessToken = data['accessToken'] as String?;
            AuthSession.refreshToken = data['refreshToken'] as String?;
            request.extra['retried'] = true;
            request.headers['Authorization'] = 'Bearer ${AuthSession.accessToken}';
            final retry = await _dio.fetch(request);
            return handler.resolve(retry);
          } catch (_) {
            AuthSession.clear();
            return handler.next(e);
          }
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _run(Future<Response<dynamic>> request) async {
    try {
      final res = await request;
      final data = res.data;
      if (data is Map<String, dynamic>) return data;
      return {'data': data};
    } on DioException catch (e) {
      final serverMessage = e.response?.data is Map
          ? (e.response!.data['message'] as String?)
          : null;
      if (serverMessage != null) {
        throw ApiException(serverMessage);
      }
      throw ApiException(
        'Could not reach the server at ${AppConstants.baseUrl}',
        isNetworkError: true,
      );
    }
  }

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
    await _run(_dio.post('/auth/phone/request-otp', data: {'phone': phone}));
  }

  Future<Map<String, dynamic>> verifyOtp(String phone, String code) async {
    final data = await _run(
      _dio.post('/auth/phone/verify', data: {'phone': phone, 'code': code}),
    );
    _saveSession(data);
    return (data['user'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> register({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    final data = await _run(
      _dio.post('/auth/register', data: {
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
      }),
    );
    _saveSession(data);
    return (data['user'] as Map<String, dynamic>?) ?? {};
  }

  Future<Map<String, dynamic>> fetchMe() async {
    final data = await _run(_dio.get('/auth/me'));
    final user = (data['user'] as Map<String, dynamic>?) ?? {};
    AuthSession.updateUser(user);
    return user;
  }

  Future<void> logout() async {
    try {
      await _dio.post('/auth/logout');
    } catch (_) {
      // Best effort — clear local session regardless.
    }
    AuthSession.clear();
  }

  Future<List<LaundryService>> fetchServices() async {
    final data = await _run(_dio.get('/services'));
    final list = (data['services'] as List?) ?? const [];
    return list
        .whereType<Map<String, dynamic>>()
        .map(LaundryService.fromApi)
        .toList();
  }

  Future<Map<String, dynamic>> createOrder({
    required BookingData booking,
    required String paymentMethod,
    String? promoCode,
  }) async {
    final data = await _run(
      _dio.post('/orders', data: {
        'serviceName': booking.service.name,
        'quantity': booking.quantity,
        'pickupDate': booking.date.toIso8601String(),
        'pickupTimeSlot': booking.timeSlot,
        'pickupAddress': booking.pickupAddress,
        'buildingNumber': booking.buildingNumber,
        'floorApartment': booking.floorApartment,
        'instructions': booking.deliveryInstructions,
        'expressPickup': booking.expressPickup,
        'paymentMethod': paymentMethod,
        if (promoCode != null) 'promoCode': promoCode,
      }),
    );
    return (data['order'] as Map<String, dynamic>?) ?? {};
  }

  Future<List<Map<String, dynamic>>> fetchOrders() async {
    final data = await _run(_dio.get('/orders'));
    final list = (data['orders'] as List?) ?? const [];
    return list.whereType<Map<String, dynamic>>().toList();
  }
}
