import 'package:yaspo_staff/model/user/user.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class UserCubit extends Cubit<User?> {
  UserCubit() : super(null);

  void setUserModel(User? userModel) {
    emit(userModel);
  }
}
