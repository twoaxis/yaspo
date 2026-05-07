import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/core/api_url.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';

final authenticatedDio = Dio(
  BaseOptions(baseUrl: baseUrl, headers: {'Content-Type': 'application/json'}),
);

bool _isRefreshing = false;
final List<Completer<String>> _failedQueue = [];

class _OfflineRequest {
  final Completer<Response> completer;
  final RequestOptions requestOptions;
  _OfflineRequest(this.completer, this.requestOptions);
}

final List<_OfflineRequest> _offlineQueue = [];
bool _isConnectivityListening = false;

bool _isOfflineError(DioException err) {
  var method = err.requestOptions.method.toUpperCase();
  if (method == 'GET') return false;

  return err.type == DioExceptionType.connectionError ||
      err.type == DioExceptionType.connectionTimeout ||
      err.type == DioExceptionType.receiveTimeout ||
      err.type == DioExceptionType.sendTimeout ||
      err.error is SocketException;
}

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

Future<Response> _waitForInternetAndRetry(RequestOptions requestOptions) {
  var completer = Completer<Response>();
  _offlineQueue.add(_OfflineRequest(completer, requestOptions));
  return completer.future;
}

void _processOfflineQueue() async {
  if (_offlineQueue.isEmpty) return;

  var queueCopy = List.of(_offlineQueue);
  _offlineQueue.clear();

  for (int i = 0; i < queueCopy.length; i++) {
    var req = queueCopy[i];
    try {
      var response = await authenticatedDio.fetch(req.requestOptions);
      req.completer.complete(response);
    } catch (e) {
      if (e is DioException && _isOfflineError(e)) {
        _offlineQueue.addAll(queueCopy.sublist(i));
        break;
      } else {
        req.completer.completeError(e);
      }
    }
  }
}

void _initConnectivityListener() {
  if (_isConnectivityListening) return;
  _isConnectivityListening = true;
  Connectivity().onConnectivityChanged.listen((event) {
    bool hasConnection = false;
    hasConnection = event.any((result) => result != ConnectivityResult.none);

    if (hasConnection) {
      GetIt.I<OfflineSyncService>().onInternetConnected();
      if (_offlineQueue.isNotEmpty) {
        _processOfflineQueue();
      }
    }
  });
}

void setupAuthenticatedDio() {
  _initConnectivityListener();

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

        if (_isOfflineError(err) &&
            originalRequest.extra['offline_retry'] != true) {
          originalRequest.extra['offline_retry'] = true;
          try {
            var response = await _waitForInternetAndRetry(originalRequest);
            return handler.resolve(response);
          } catch (e) {
            return handler.reject(e as DioException);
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

              if (newAccessToken != null &&
                  newAccessToken.toString().isNotEmpty) {
                String finalRefreshToken =
                    (newRefreshToken != null &&
                        newRefreshToken.toString().isNotEmpty)
                    ? newRefreshToken
                    : refreshToken!;

                await GetIt.I<TokenStorageService>().setTokens(
                  newAccessToken,
                  finalRefreshToken,
                );
                authenticatedDio.options.headers['Authorization'] =
                    'Bearer $newAccessToken';
                _processQueue(null, newAccessToken);

                originalRequest.headers['Authorization'] =
                    'Bearer $newAccessToken';
                var retryResponse = await authenticatedDio.fetch(
                  originalRequest,
                );
                return handler.resolve(retryResponse);
              } else {
                throw DioException(
                  requestOptions: originalRequest,
                  error: 'Refresh returned empty access token',
                );
              }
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
