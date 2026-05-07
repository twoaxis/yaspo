import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/auth_service.dart';
import 'package:yaspo_mobile/abstract/token_storage_service.dart';
import 'package:yaspo_mobile/model/user/user.dart';
import 'package:yaspo_mobile/util/token_util.dart';

class UserCubit extends Cubit<User?> {
  UserCubit() : super(null);

  void setUserModel(User? userModel) {
    emit(userModel);
  }

  Future<void> refreshSession() async {
    var tokenStorage = GetIt.I<TokenStorageService>();
    var authService = GetIt.I<AuthService>();

    var refreshToken = await tokenStorage.getRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return;

    try {
      var response = await authService.refresh(refreshToken);

      if (response.accessToken.isNotEmpty) {
        String newRefreshToken = response.refreshToken.isNotEmpty
            ? response.refreshToken
            : refreshToken;

        await tokenStorage.setTokens(response.accessToken, newRefreshToken);

        var newUser = TokenUtil.decodeToken(response.accessToken);
        emit(newUser);
      }
    } catch (e) {
      rethrow;
    }
  }
}
