import "package:mockito/annotations.dart";
import "package:yaspo_staff/abstract/auth_service.dart";
import "package:yaspo_staff/model/user/user.dart";
import "package:yaspo_staff/model/auth/auth_response_model.dart";

@GenerateMocks([
  AuthService,
  AuthResponse,
  User
])
void main() {}