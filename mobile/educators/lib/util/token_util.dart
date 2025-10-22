import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:yaspo_educators/model/user/user.dart';

class TokenUtil {
  static User decodeToken(String accessToken) {
    final decoded = JwtDecoder.decode(accessToken);

    return User.fromJson(decoded);
  }
}