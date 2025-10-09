import 'package:dio/dio.dart';
import 'package:yaspo_educators/core/api_url.dart';
import 'package:yaspo_educators/model/auth_response_model.dart';

Dio dio = Dio();

class AuthService {
  static Future<AuthResponseModel> loginService(
    String email,
    String password,
  ) async {
    try {
      Response response = await dio.post(
        '$baseUrl/auth/login',
        data: {'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final String accessToken = response.data['access_token'];
        final String refreshToken = response.data['refresh_token'];
        return AuthResponseModel(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      } else {
        throw 'Unexpected error: ${response.statusCode}';
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw 'Invalid or missing fields.';
      } else if (e.response?.statusCode == 401) {
        throw 'Invalid email or password.';
      } else {
        throw 'Login failed. Please try again.';
      }
    }
  }

  static Future<AuthResponseModel> refreshTokenService(
    String refreshToken,
  ) async {
    try {
      Response response = await dio.post(
        '$baseUrl/auth/refresh',
        data: refreshToken,
      );

      if (response.statusCode == 200) {
        final String accessToken = response.data['access_token'];
        final String refreshToken = response.data['refresh_token'];
        return AuthResponseModel(
          accessToken: accessToken,
          refreshToken: refreshToken,
        );
      } else {
        throw 'Unexpected error: ${response.statusCode}';
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 400) {
        throw 'Invalid or missing fields.';
      } else if (e.response?.statusCode == 401) {
        throw 'Invalid token.';
      } else {
        throw '';
      }
    }
  }
}
