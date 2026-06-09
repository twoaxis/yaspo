import 'dart:async';

import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/core/api_url.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:flutter/material.dart';
import 'package:yaspo_mobile/helpers/global_navigator_key.dart';

final authenticatedDio = Dio(
  BaseOptions(baseUrl: baseUrl, headers: {'Content-Type': 'application/json'}),
);

bool _isRefreshing = false;
final List<Completer<String>> _failedQueue = [];

Future<String> _waitForTokenRefresh() {
  var completer = Completer<String>();
  _failedQueue.add(completer);
  return completer.future;
}

void _processQueue(Object? error, String? token) {
  for (var completer in _failedQueue) {
    if (error != null) {
      completer.completeError(error);
    } else {
      completer.complete(token);
    }
  }
  _failedQueue.clear();
}

void setupAuthenticatedDio() {
  authenticatedDio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        var accessToken = await GetIt.I<TokenStorageService>().getAccessToken();
        if (accessToken != null) {
          options.headers['Authorization'] = 'Bearer $accessToken';
        }
        return handler.next(options);
      },
      onError: (err, handler) async {
        var originalRequest = err.requestOptions;

        if (err.response?.statusCode == 403 && err.response?.data != null && err.response?.data['error'] != null) {
          String errorMsg = err.response!.data['error'];
          if (errorMsg.contains('PLAN_LIMIT_REACHED') || errorMsg.contains('AI_QUIZ_NOT_ALLOWED')) {
            var context = navigatorKey.currentContext;
            if (context != null) {
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(errorMsg)));
            }
            return handler.reject(err);
          }
        }

        if (err.response?.statusCode == 401 &&
            originalRequest.extra['retry'] != true) {
          originalRequest.extra['retry'] = true;

          if (_isRefreshing) {
            try {
              var token = await _waitForTokenRefresh();
              originalRequest.headers['Authorization'] = 'Bearer $token';
              var retryResponse = await authenticatedDio.fetch(originalRequest);
              return handler.resolve(retryResponse);
            } catch (e) {
              return handler.reject(e as DioException);
            }
          } else {
            _isRefreshing = true;
            try {
              var refreshToken = await GetIt.I<TokenStorageService>()
                  .getRefreshToken();
              var response = await Dio().post(
                '$baseUrl/auth/refresh',
                data: {'refresh_token': refreshToken},
              );

              var newAccessToken = response.data['access_token'];
              var newRefreshToken = response.data['refresh_token'];

              await GetIt.I<TokenStorageService>().setTokens(
                newAccessToken,
                newRefreshToken,
              );
              authenticatedDio.options.headers['Authorization'] =
                  'Bearer $newAccessToken';
              _processQueue(null, newAccessToken);

              originalRequest.headers['Authorization'] =
                  'Bearer $newAccessToken';
              var retryResponse = await authenticatedDio.fetch(originalRequest);
              return handler.resolve(retryResponse);
            } catch (e) {
              _processQueue(e, null);
              return handler.reject(e as DioException);
            } finally {
              _isRefreshing = false;
            }
          }
        }

        return handler.next(err);
      },
    ),
  );
}
