import 'package:dio/dio.dart';

import '../auth_session.dart';
import '../constants/app_constants.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.isNetworkError = false});

  final String message;
  final bool isNetworkError;

  @override
  String toString() => message;
}

/// Thin Dio client for the laundry-api backend.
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
          final isAuthCall = request.path.endsWith('/auth/refresh');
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


  Future<Map<String, dynamic>> get(String path) => _run(_dio.get(path));

  Future<Map<String, dynamic>> post(String path, {Map<String, dynamic>? data}) =>
      _run(_dio.post(path, data: data));
}
