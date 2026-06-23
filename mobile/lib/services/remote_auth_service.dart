import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/core/api_url.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/auth_exception.dart';
import 'package:yaspo_mobile/model/auth/auth_response_model.dart';

class RemoteAuthService extends AuthService {
  @override
  Future<void> signup(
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
          "fcm_token": fcmToken,
        },
      );

      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw UserExistException();
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<AuthResponse> verifySignup(
    String email,
    String otp,
    String fcmToken,
  ) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/signup/verify',
        data: {
          "email": email,
          "otp": otp,
          "fcm_token": fcmToken,
        },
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
      await authenticatedDio.post(
        '/auth/logout',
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

  @override
  Future<void> resetPassword(String email) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/reset-password',
        data: {"email": email},
      );
      if (response.statusCode == 200) {
        return;
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetPasswordVerify(String email, String otp) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/reset-password/verify',
        data: {"email": email, "otp": otp},
      );
      if (response.statusCode == 200) {
        return;
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetPasswordSubmit(
    String email,
    String otp,
    String newPassword,
  ) async {
    try {
      Response response = await Dio().post(
        '$baseUrl/auth/reset-password/submit',
        data: {"email": email, "otp": otp, "new_password": newPassword},
      );
      if (response.statusCode == 200) {
        return;
      }
    } catch (e) {
      rethrow;
    }
  }
}
