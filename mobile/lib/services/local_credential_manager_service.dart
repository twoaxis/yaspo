import 'package:credential_manager/credential_manager.dart';
import 'package:hive/hive.dart';
import 'package:yaspo_mobile/abstract/credential_manager_service.dart';

class LocalCredentialManagerService extends CredentialManagerService {
  final CredentialManager _credentialManager = CredentialManager();

  Box<String>? _savedEmailsBox;
  final String _boxName = 'saved_credentials_box';

  @override
  Future<void> init() async {
    if (_credentialManager.isSupportedPlatform) {
      await _credentialManager.init(
        preferImmediatelyAvailableCredentials: true,
      );
    }

    try {
      _savedEmailsBox = await Hive.openBox<String>(_boxName);
    } catch (_) {}
  }

  @override
  Future<void> saveCredentials(String email, String password) async {
    if (!_credentialManager.isSupportedPlatform) return;

    if (_savedEmailsBox != null && _savedEmailsBox!.containsKey(email)) {
      return;
    }

    try {
      await _credentialManager.savePasswordCredentials(
        PasswordCredential(username: email, password: password),
      );

      if (_savedEmailsBox != null) {
        await _savedEmailsBox!.put(email, email);
      }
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
