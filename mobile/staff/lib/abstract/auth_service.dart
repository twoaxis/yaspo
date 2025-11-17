import 'package:yaspo_staff/model/auth/auth_response_model.dart';

abstract class AuthService {
  Future<AuthResponse> login({
    required String email,
    required String password,
  });

  Future<AuthResponse> refresh({
    required String refreshToken,
  });
}