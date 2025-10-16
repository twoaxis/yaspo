import 'package:jwt_decoder/jwt_decoder.dart';

class TokenUtil {
  static Map<String, dynamic> decodeToken(String accessToken) {
    return JwtDecoder.decode(accessToken);
  }
}