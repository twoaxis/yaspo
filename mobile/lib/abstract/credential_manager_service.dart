import 'package:credential_manager/credential_manager.dart';

abstract class CredentialManagerService {
  Future<void> init();
  Future<void> saveCredentials(String email, String password);
  Future<PasswordCredential?> getCredentials();
}