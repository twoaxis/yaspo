import 'package:dio/dio.dart';
import 'package:yaspo_educators/core/api_network.dart';
import 'package:yaspo_educators/core/api_url.dart';
import 'package:yaspo_educators/exceptions/auth_exception.dart';
import 'package:yaspo_educators/model/auth_response_model.dart';

class AuthService {
  AuthService({required this.apiClient});
  ApiClient apiClient;
  Future<AuthResponseModel> loginService({
    required String email,
    required String password,
  }) async {
    Response response = await apiClient.post(
      data: {"email": email, "password": password},
      '$baseUrl/auth/login',
    );
    if (response.statusCode == 200) {
      final String accessToken = response.data['access_token'];
      final String refreshToken = response.data['refresh_token'];
      return AuthResponseModel(
        accessToken: accessToken,
        refreshToken: refreshToken,
      );
    } else if (response.statusCode == 401) {
      throw InvalidCredentialException();
    } else {
      throw Error();
    }
  }
}
