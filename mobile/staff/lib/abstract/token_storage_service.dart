abstract class TokenStorageService {
  Future<String?> getAccessToken();
  Future<String?> getRefreshToken();

  Future setTokens({ required String accessToken, required String refreshToken });
  Future clearTokens();
}