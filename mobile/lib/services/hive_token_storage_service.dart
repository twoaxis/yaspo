import 'package:hive/hive.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';

class HiveTokenStorageService extends TokenStorageService {
  @override
  Future<String?> getAccessToken() async {
    var tokenBox = await Hive.openBox('token');
    return tokenBox.get('access_token');
  }

  @override
  Future<String?> getRefreshToken() async {
    var tokenBox = await Hive.openBox('token');
    return tokenBox.get('refresh_token');
  }

  @override
  Future setTokens(String accessToken, String refreshToken) async {
    var tokenBox = await Hive.openBox('token');

    tokenBox.putAll({
      'access_token': accessToken,
      'refresh_token': refreshToken,
    });
  }

  @override
  Future clearTokens() async {
    var tokenBox = await Hive.openBox('token');
    tokenBox.deleteAll(["access_token", "refresh_token"]);
  }
}
