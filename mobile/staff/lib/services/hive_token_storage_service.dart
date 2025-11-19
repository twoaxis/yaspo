import 'package:hive/hive.dart';
import 'package:yaspo_staff/abstract/token_storage_service.dart';

class HiveTokenStorageService extends TokenStorageService {
  @override
  Future<String?> getAccessToken() async {
    final tokenBox = await Hive.openBox('token');
    return tokenBox.get('access_token');
  }

  @override
  Future<String?> getRefreshToken() async {
    final tokenBox = await Hive.openBox('token');
    return tokenBox.get('refresh_token');
  }

  @override
  Future setTokens({
    required String accessToken,
    required String refreshToken,
  }) async {
    final tokenBox = await Hive.openBox('token');

    tokenBox.putAll({
      'access_token': accessToken,
      'refresh_token': refreshToken,
    });
  }

  @override
  Future clearTokens() async {
    final tokenBox = await Hive.openBox('token');
    tokenBox.deleteAll(["access_token", "refresh_token"]);
  }
}
