import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:yaspo_mobile/model/user/user.dart';

class TokenUtil {
  static User decodeToken(String accessToken) {
    var decoded = JwtDecoder.decode(accessToken);

    return User.fromJson(decoded);
  }
}
