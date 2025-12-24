abstract class TokenStorageService {
  Future<String?> getAccessToken();

  Future<String?> getRefreshToken();

  Future setTokens(String accessToken, String refreshToken);

  Future clearTokens();
}
