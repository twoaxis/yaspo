import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/user/user.dart';

class UserCubit extends Cubit<User?> {
  UserCubit() : super(null);

  void setUserModel(User? userModel) {
    emit(userModel);
  }
}
