import 'package:yaspo_mobile/model/class/class_model.dart';

abstract class ClassService {
  Future<List<ClassModel>> getClasses();
  Future<List<ClassModel>> getMyClasses();
  Future<void> createClass(String name);
  Future<void> deleteClass(String id);
  Future<void> updateClass(String id, String name);
}
