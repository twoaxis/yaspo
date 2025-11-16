import "package:mockito/annotations.dart";
import "package:yaspo_staff/abstract/auth_service.dart";
import "package:yaspo_staff/util/token_util.dart";
import "package:yaspo_staff/abstract/token_storage_service.dart";
import "package:yaspo_staff/model/user/user.dart";
import "package:yaspo_staff/model/auth/auth_response_model.dart";

@GenerateMocks([
  AuthService,
  TokenStorageService,
  AuthResponse,
  TokenUtil,
])
void main() {}