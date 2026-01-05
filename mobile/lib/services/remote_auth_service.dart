import 'package:dio/dio.dart';
import 'package:yaspo_staff/abstract/auth_service.dart';
import 'package:yaspo_staff/core/api_url.dart';
import 'package:yaspo_staff/exceptions/auth_exception.dart';
import 'package:yaspo_staff/model/auth/auth_response_model.dart';

class RemoteAuthService extends AuthService {
  @override
  Future<AuthResponse> login({
    required String email,
    required String password,
    String? fcmToken,
  }) async {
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
  Future<AuthResponse> refresh({required String refreshToken}) async {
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
