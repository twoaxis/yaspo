import 'dart:developer';
import 'package:hive/hive.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

Future<String?> getUserNameFromToken(String accessToken) async {
  try {
    final decoded = JwtDecoder.decode(accessToken);
    return decoded["name"];
  } catch (e) {
    log('❌ Failed to decode NAME from token: $e');
    return null;
  }
}

Future<Map<String, dynamic>?> getTenantFromToken(String accessToken) async {
  try {
    final decoded = JwtDecoder.decode(accessToken);
    return decoded["tenant"];
  } catch (e) {
    log('❌ Failed to decode TENANT from token: $e');
    return null;
  }
}

Future<String?> getUserTypeFromToken(String accessToken) async {
  try {
    final decoded = JwtDecoder.decode(accessToken);
    if (decoded['type'] == 'STAFF') {
      log('Successfully loged in as a Staff');
      return decoded["type"];
    } else {
      log('Type isn\'t staff, Logging out...');
      return null;
    }
  } catch (e) {
    log('❌ Failed to decode TYPE from token: $e');
    return null;
  }
}

Future<void> saveAccessToken(String accessToken) async {
  final tokenBox = await Hive.openBox('token');
  await tokenBox.put('access_token', accessToken);
  log('✅ Access token saved.');
}

Future<Map<String, dynamic>?> getDecodedAccessToken() async {
  final tokenBox = await Hive.openBox('token');
  final accessToken = tokenBox.get('access_token');

  if (accessToken == null) {
    log('❌ Access token is null.');
    return null;
  }
  if (JwtDecoder.isExpired(accessToken)) {
    final expiry = JwtDecoder.getExpirationDate(accessToken);
    log('⏰ Token is expired. Expired at: $expiry');
    return null;
  }

  try {
    final decoded = JwtDecoder.decode(accessToken);
    log('✅ Token is valid. Decoded data: $decoded');
    return decoded;
  } catch (e) {
    log('❌ Error decoding token: $e');
    return null;
  }
}
