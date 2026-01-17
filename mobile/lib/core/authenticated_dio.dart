import 'dart:async';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/core/api_url.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';

var authenticatedDio = Dio(
  BaseOptions(baseUrl: baseUrl, headers: {'Content-Type': 'application/json'}),
);

Completer<void>? _refreshCompleter;

Future<void> _refreshToken() async {
  if (_refreshCompleter != null) {
    return _refreshCompleter!.future;
  }

  _refreshCompleter = Completer<void>();

  try {
    var refreshToken = await GetIt.I<TokenStorageService>().getRefreshToken();

    if (refreshToken == null) {
      throw Exception('No refresh token');
    }

    var response = await Dio().post(
      '$baseUrl/auth/refresh',
      data: {'refresh_token': refreshToken},
    );

    await GetIt.I<TokenStorageService>().setTokens(
      response.data['access_token'],
      response.data['refresh_token'],
    );

    _refreshCompleter!.complete();
  } catch (e) {
    _refreshCompleter!.completeError(e);
    rethrow;
  } finally {
    _refreshCompleter = null;
  }
}

void setupAuthenticatedDio() {
  authenticatedDio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) async {
        if (_refreshCompleter != null) {
          await _refreshCompleter!.future;
        }

        var token = await GetIt.I<TokenStorageService>().getAccessToken();

        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }

        handler.next(options);
      },
      onError: (err, handler) async {
        var request = err.requestOptions;

        if (err.response?.statusCode == 401 && request.extra['retry'] != true) {
          request.extra['retry'] = true;

          try {
            await _refreshToken();

            var token = await GetIt.I<TokenStorageService>().getAccessToken();

            request.headers['Authorization'] = 'Bearer $token';

            var response = await authenticatedDio.fetch(request);
            return handler.resolve(response);
          } catch (_) {
            return handler.reject(err);
          }
        }
        handler.next(err);
      },
    ),
  );
}
