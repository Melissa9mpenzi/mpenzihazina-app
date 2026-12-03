import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/foundation.dart';

const apiBase = String.fromEnvironment(
  'API_BASE',
  defaultValue: kReleaseMode
      ? 'https://mpenzihazina-api.onrender.com'
      : kIsWeb
          ? 'http://localhost:8000'
          : 'http://10.0.2.2:8000',
);
const _storage = FlutterSecureStorage();

class Api {
  Api() {
    dio = Dio(
      BaseOptions(
        baseUrl: '$apiBase/v1',
        connectTimeout: const Duration(seconds: 70),
        receiveTimeout: const Duration(seconds: 70),
      ),
    )..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) async {
            final token = await _storage.read(key: 'token');
            if (token != null) {
              options.headers['Authorization'] = 'Bearer $token';
            }
            handler.next(options);
          },
        ),
      );
  }

  late final Dio dio;
  Future<bool> hasToken() async => await _storage.read(key: 'token') != null;
  Future<void> saveToken(String token) =>
      _storage.write(key: 'token', value: token);
  Future<void> clearToken() => _storage.delete(key: 'token');
  Future<void> logout() async {
    final token = await _storage.read(key: 'token');
    await clearToken();
    if (token == null) return;

    final logoutDio = Dio(
      BaseOptions(
        baseUrl: '$apiBase/v1',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      ),
    );
    await logoutDio.post(
      '/auth/logout',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        sendTimeout: const Duration(seconds: 5),
      ),
    );
  }

  Future<void> requestCode(String email) =>
      dio.post('/auth/request-code', data: {'email': email});
  Future<void> verifyCode(String email, String code) async {
    final response = await dio.post(
      '/auth/verify-code',
      data: {'email': email, 'code': code},
    );
    await saveToken(response.data['token'] as String);
  }

  Future<List<Map<String, dynamic>>> events() async =>
      List<Map<String, dynamic>>.from((await dio.get('/events')).data as List);
  Future<Map<String, dynamic>> event(int id) async =>
      Map<String, dynamic>.from((await dio.get('/events/$id')).data as Map);
  Future<List<Map<String, dynamic>>> payments(int contributorId) async =>
      List<Map<String, dynamic>>.from(
          (await dio.get('/contributors/$contributorId/payments')).data
              as List);
  Future<void> createEvent(Map<String, dynamic> data) =>
      dio.post('/events', data: data);
  Future<void> addContributor(int eventId, Map<String, dynamic> data) =>
      dio.post('/events/$eventId/contributors', data: data);
  Future<void> addPayment(int contributorId, Map<String, dynamic> data) =>
      dio.post('/contributors/$contributorId/payments', data: data);
  Future<Map<String, dynamic>> share(
    int eventId,
    String mode, {
    bool reset = false,
  }) async =>
      Map<String, dynamic>.from(
        (await dio.post(
          '/events/$eventId/share',
          data: {'mode': mode, 'reset': reset},
        ))
            .data as Map,
      );
  Future<void> deleteAccount() => dio.delete('/me');
}

String errorText(Object error) {
  if (error is DioException) {
    final detail = error.response?.data is Map
        ? (error.response!.data as Map)['detail']
        : null;
    if (detail is String) return detail;
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return 'No internet connection. Please try again.';
    }
  }
  return 'Something went wrong. Please try again.';
}
