import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/core/api_url.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/model/auth/auth_response_model.dart';

class RemoteAuthService extends AuthService {
  @override
  Future<AuthResponse> signup(
    String name,
    String email,
    String password,
    String fcmToken,
  ) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/signup',
        data: {
          "name": name,
          "email": email,
          "password": password,
          "fcmToken": fcmToken,
        },
      );

      if (response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw UserExistException();
      }
    } catch (e) {
      rethrow;
    }
    return AuthResponse.empty();
  }

  @override
  Future<AuthResponse> login(
    String email,
    String password,
    String fcmToken,
  ) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/login',
        data: {"email": email, "password": password, "fcm_token": fcmToken},
      );
      if (response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw InvalidCredentialException();
      }
    } catch (e) {
      rethrow;
    }
    return AuthResponse.empty();
  }

  @override
  Future<void> logout(String refreshToken, String fcmToken) async {
    try {
      await Dio().post(
        '$baseUrl/auth/logout',
        data: {'refresh_token': refreshToken, 'fcm_token': fcmToken},
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return;
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AuthResponse> refresh(String refreshToken) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/refresh',
        data: {"refresh_token": refreshToken},
      );
      if (response.statusCode == 200) {
        return AuthResponse.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw InvalidCredentialException();
      }
    } catch (e) {
      rethrow;
    }
    return AuthResponse.empty();
  }
}
