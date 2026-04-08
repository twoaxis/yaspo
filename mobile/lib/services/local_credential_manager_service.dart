import 'package:credential_manager/credential_manager.dart';
import 'package:yaspo_mobile/abstract/credential_manager_service.dart';

class LocalCredentialManagerService extends CredentialManagerService {
  final CredentialManager _credentialManager = CredentialManager();

  @override
  Future<void> init() async {
    if (_credentialManager.isSupportedPlatform) {
      await _credentialManager.init(
        preferImmediatelyAvailableCredentials: true,
      );
    }
  }

  @override
  Future<void> saveCredentials(String email, String password) async {
    if (!_credentialManager.isSupportedPlatform) return;
    try {
      await _credentialManager.savePasswordCredentials(
        PasswordCredential(username: email, password: password),
      );
    } catch (_) {
      // Ignore errors during save (user might cancel or platform issue)
    }
  }

  @override
  Future<PasswordCredential?> getCredentials() async {
    if (!_credentialManager.isSupportedPlatform) return null;
    try {
      var credentials = await _credentialManager.getCredentials(
        fetchOptions: FetchOptionsAndroid(passwordCredential: true),
      );
      return credentials.passwordCredential;
    } catch (_) {
      return null;
    }
  }
}
