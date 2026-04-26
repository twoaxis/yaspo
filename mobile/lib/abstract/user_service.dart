import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/user/user.dart';

abstract class UserService {
  Future<void> updateSelfProfile(String name);
  Future<User> getUserById(String id);
  Future<List<ClassModel>> getMyClasses();
}
