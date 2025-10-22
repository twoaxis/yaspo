import 'package:dio/dio.dart';
import 'package:yaspo_educators/core/api_url.dart';
import 'package:yaspo_educators/exceptions/auth_exception.dart';
import 'package:yaspo_educators/model/auth/auth_response_model.dart';

class AuthService {

  AuthService();

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {

    try {
      Response response = await Dio().post(
        '$baseUrl/auth/login',
        data: {"email": email, "password": password},
      );
      if (response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      }
    }
    on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw InvalidCredentialException();
      }
    }
    catch(e) {
      rethrow;
    }
    return AuthResponse.empty();

  }
  Future<AuthResponse> refresh({
    required String refreshToken,
  }) async {

    try {
      Response response = await Dio().post(
        '$baseUrl/auth/refresh',
        data: {"refresh_token": refreshToken },
      );
      if (response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      }
    }
    on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw InvalidCredentialException();
      }
    }
    catch(e) {
      rethrow;
    }
    return AuthResponse.empty();
  }
}
