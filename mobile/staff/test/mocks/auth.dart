import "package:mockito/annotations.dart";
import "package:yaspo_staff/abstract/auth_service.dart";
import "package:yaspo_staff/abstract/token_storage_service.dart";

@GenerateMocks([
  AuthService,
  TokenStorageService,
])
void main() {}