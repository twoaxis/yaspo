import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/token_storage_service.dart';
import 'package:yaspo_staff/core/api_url.dart';
import 'package:yaspo_staff/helpers/global_navigator_key.dart';
import 'package:flutter/material.dart';
import 'package:yaspo_staff/ui/onboarding/login/screen/login_page.dart';

class ApiClient {
  late Dio dio;

  bool isRefreshing = false;
  Completer<void>? refreshCompleter;

  final List<PendingRequest> requestQueue = [];

  ApiClient() {
    dio = Dio(BaseOptions(baseUrl: baseUrl));

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await GetIt.I<TokenStorageService>().getAccessToken();

          if (isRefreshing) {
            final completer = Completer<Response>();
            requestQueue.add(PendingRequest(options, completer));
            return;
          }

          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            return await handle401(error, handler);
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<void> handle401(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final refreshToken = await GetIt.I<TokenStorageService>().getRefreshToken();

    if (refreshToken == null) {
      return logout(handler, error);
    }

    if (isRefreshing) {
      await refreshCompleter!.future;
      return retry(error, handler);
    }

    isRefreshing = true;
    refreshCompleter = Completer<void>();

    try {
      final response = await dio.post(
        "/auth/refresh",
        data: {"refresh_token": refreshToken},
        options: Options(headers: {"Accept": "application/json"}),
      );

      final newAccess = response.data["access_token"];
      final newRefresh = response.data["refresh_token"];

      await GetIt.I<TokenStorageService>().setTokens(
        accessToken: newAccess,
        refreshToken: newRefresh,
      );

      isRefreshing = false;
      refreshCompleter?.complete();

      await processQueue();

      return retry(error, handler);
    } catch (_) {
      isRefreshing = false;
      refreshCompleter?.complete();
      return logout(handler, error);
    }
  }

  Future<void> processQueue() async {
    final token = await GetIt.I<TokenStorageService>().getAccessToken();

    for (final req in requestQueue) {
      req.options.headers['Authorization'] = 'Bearer $token';

      final response = await dio.request(
        req.options.path,
        data: req.options.data,
        queryParameters: req.options.queryParameters,
        options: Options(
          method: req.options.method,
          headers: req.options.headers,
        ),
      );

      req.completer.complete(response);
    }

    requestQueue.clear();
  }

  Future<void> retry(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final requestOptions = error.requestOptions;

    final token = await GetIt.I<TokenStorageService>().getAccessToken();
    requestOptions.headers['Authorization'] = 'Bearer $token';

    final response = await dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: requestOptions.headers,
      ),
    );

    handler.resolve(response);
  }

  Future<void> logout(
    ErrorInterceptorHandler handler,
    DioException error,
  ) async {
    await GetIt.I<TokenStorageService>().clearTokens();

    final nav = navigatorKey.currentState;
    if (nav != null) {
      nav.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginPage()),
        (_) => false,
      );
    }

    handler.next(error);
  }

  Future<Response> sendAuthorizedRequest({
    required String method,
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    if (isRefreshing) {
      final options = RequestOptions(
        path: url,
        data: data,
        queryParameters: queryParameters,
        method: method,
        headers: headers ?? {},
      );

      final completer = Completer<Response>();
      requestQueue.add(PendingRequest(options, completer));
      return completer.future;
    }

    return await dio.request(
      url,
      data: data,
      queryParameters: queryParameters,
      options: Options(method: method, headers: headers),
    );
  }
}

class PendingRequest {
  final RequestOptions options;
  final Completer<Response> completer;

  PendingRequest(this.options, this.completer);
}
