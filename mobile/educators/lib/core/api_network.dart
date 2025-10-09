import 'dart:developer';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:yaspo_educators/core/api_url.dart';
import 'package:yaspo_educators/services/navigation_service.dart';
import 'package:yaspo_educators/ui/onboarding/login/screen/login_page.dart';

class ApiClient {
  late Dio dio;

  ApiClient() {
    dio = Dio();
    dio.options.baseUrl = baseUrl;
    dio.options.connectTimeout = const Duration(seconds: 20);
    dio.options.receiveTimeout = const Duration(seconds: 20);
    dio.options.sendTimeout = const Duration(seconds: 0);
  }

  Future<Response> post(
    String endpoint, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
  }) async {
    try {
      final response = await dio.post(
        endpoint,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          headers: {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
            ...?headers,
          },
          validateStatus: (status) => true,
        ),
      );
      return response;
    } on DioException catch (e) {
      throw (e.toString());
    }
  }

  Future<Response> sendAuthorizedRequest({
    required String method,
    required String url,
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
    Map<String, dynamic>? headers,
  }) async {
    final tokenBox = await Hive.openBox('token');
    String? accessToken = tokenBox.get('access_token');
    String? refreshToken = tokenBox.get('refresh_token');

    try {
      final response = await dio.request(
        url,
        data: data,
        queryParameters: queryParameters,
        options: Options(
          method: method,
          headers: {
            if (headers != null) ...headers,
            if (accessToken != null) 'Authorization': 'Bearer $accessToken',
          },
        ),
      );
      return response;
    } on DioException catch (e) {
      if (e.response?.statusCode == 401 && refreshToken != null) {
        try {
          log('Access token expired. Trying to refresh...');
          log('Refresh token: $refreshToken');

          final refreshUrl = Uri.parse('$baseUrl/v1/auth/refresh').toString();

          final refreshResponse = await dio.post(
            refreshUrl,
            data: {'refresh_token': refreshToken},
            options: Options(
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
              },
            ),
          );

          final newAccessToken = refreshResponse.data['access_token'];
          final newRefreshToken = refreshResponse.data['refresh_token'];

          log('New access token: $newAccessToken');
          log('New refresh token: $newRefreshToken');

          await tokenBox.put('access_token', newAccessToken);
          await tokenBox.put('refresh_token', newRefreshToken);

          final retryResponse = await dio.request(
            url,
            data: data,
            queryParameters: queryParameters,
            options: Options(
              method: method,
              headers: {
                if (headers != null) ...headers,
                'Authorization': 'Bearer $newAccessToken',
              },
            ),
          );
          return retryResponse;
        } catch (refreshError) {
          log('Refresh token failed: $refreshError');

          await tokenBox.delete('access_token');
          await tokenBox.delete('refresh_token');

          final currentState = navigatorKey.currentState;
          if (currentState != null) {
            currentState.pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginPage()),
              (route) => false,
            );
          }

          rethrow;
        }
      } else {
        rethrow;
      }
    }
  }
}
