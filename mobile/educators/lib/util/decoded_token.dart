import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:yaspo_educators/model/user/user_model.dart';
import 'package:yaspo_educators/model/user/tenant.dart';
import 'package:yaspo_educators/enums/permission.dart';
import 'package:yaspo_educators/enums/user_type.dart';

class TokenUtil {
  static UserModel decodeToken(String accessToken) {
    final decoded = JwtDecoder.decode(accessToken);

    return UserModel(
      id: decoded["sub"] ?? '',
      name: decoded["name"] ?? '',
      email: decoded["email"] ?? '',
      tenant: decoded["tenant"] != null
          ? TenantModel.fromJson(decoded["tenant"])
          : null,
      type: UserType.values.firstWhere(
        (e) => e.name.toUpperCase() == decoded["type"].toString().toUpperCase(),
        orElse: () => UserType.STAFF,
      ),
      permission: Permission.values.firstWhere(
        (e) =>
            e.name.toUpperCase() ==
            decoded["permissions"].toString().toUpperCase(),
        orElse: () => Permission.MANAGE_STAFF,
      ),
    );
  }
}
