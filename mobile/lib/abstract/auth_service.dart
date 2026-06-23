import 'package:yaspo_mobile/model/auth/auth_response_model.dart';

abstract class AuthService {
  Future<void> signup(
    String name,
    String email,
    String password,
    String fcmToken,
  );
  Future<AuthResponse> verifySignup(
    String email,
    String otp,
    String fcmToken,
  );
  Future<AuthResponse> login(String email, String password, String fcmToken);
  Future<void> logout(String refreshToken, String fcmToken);
  Future<AuthResponse> refresh(String refreshToken);
  Future<void> resetPassword(String email);
  Future<void> resetPasswordVerify(String email, String otp);
  Future<void> resetPasswordSubmit(
    String email,
    String otp,
    String newPassword,
  );
}
