import 'package:yaspo_mobile/model/auth/auth_response_model.dart';

abstract class AuthService {
  Future<AuthResponse> login(String email, String password);

  Future<AuthResponse> refresh(String refreshToken);
}
