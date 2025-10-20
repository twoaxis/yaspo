import 'package:yaspo_educators/model/user/user_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserCubit extends Cubit<UserModel?> {
  UserCubit() : super(null);

  void setUserModel(UserModel? userModel) {
    emit(userModel);
  }
}
