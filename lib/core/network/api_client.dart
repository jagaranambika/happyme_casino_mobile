// Mirrors src/lib/api.ts — same base URL, same timeout, same interceptor rules
// (attach bearer token; 401 → session expired; 403 restriction → force logout;
// geo-block → surface the restricted-location screen).

import 'dart:async';

import 'package:dio/dio.dart';

import '../config/env.dart';
import '../storage/auth_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient({required AuthStore authStore, Dio? dio})
      : _authStore = authStore,
        _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: Env.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                sendTimeout: const Duration(seconds: 15),
                headers: {'Content-Type': 'application/json'},
                // Let non-2xx flow into the error interceptor rather than
                // throwing on, say, a 400 with a useful validation body.
                validateStatus: (status) => status != null && status < 400,
              ),
            ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final token = _authStore.token;
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (e, handler) async {
          final error = ApiException.fromDio(e);
          final hasToken = _authStore.isAuthenticated;

          // Only signal expiry when there *was* a session. A 401 on /login just
          // means wrong credentials — the screen shows that inline.
          if (error.statusCode == 401 && hasToken) {
            await _authStore.markExpired();
          }

          // Mid-session restriction: the backend 403s every authenticated
          // request once a player is restricted, so log out immediately.
          if (error.statusCode == 403 && hasToken && error.isRestriction) {
            await _authStore.markRestricted(error.message);
          }

          if (error.isGeoBlocked) {
            geoBlocked.add(error.message);
          }

          handler.next(e);
        },
      ),
    );
  }

  final Dio _dio;
  final AuthStore _authStore;

  /// Emits when the backend declines an action because of the player's
  /// location. Replaces the web app's `geo:restricted` window event.
  final StreamController<String> geoBlocked = StreamController.broadcast();

  Dio get raw => _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? query,
    Options? options,
  }) =>
      _send(() => _dio.get(path, queryParameters: query, options: options));

  Future<Map<String, dynamic>> post(
    String path, {
    Object? body,
    Map<String, dynamic>? query,
    Options? options,
  }) =>
      _send(() => _dio.post(
            path,
            data: body,
            queryParameters: query,
            options: options,
          ));

  Future<Map<String, dynamic>> _send(
    Future<Response<dynamic>> Function() request,
  ) async {
    try {
      final res = await request();
      final data = res.data;
      if (data is Map<String, dynamic>) return data;
      // Some endpoints answer with a bare list or an empty body; normalise so
      // callers always get a map.
      return {'data': data};
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }

  void dispose() {
    geoBlocked.close();
    _dio.close(force: true);
  }
}
