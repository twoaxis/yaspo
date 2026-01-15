import 'package:yaspo_mobile/model/auth/auth_response_model.dart';

abstract class AuthService {
  Future<AuthResponse> signup(
    String name,
    String email,
    String password,
    String fcmToken,
  );
  Future<AuthResponse> login(String email, String password, String fcmToken);
  Future<void> logout(String refreshToken, String fcmToken);
  Future<AuthResponse> refresh(String refreshToken);
}
