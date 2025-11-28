import 'package:yaspo_staff/model/student/student.dart';

abstract class StudentService {
  Future<List<Student>> getStudents();
  Future<Student> addStudent({required String name, required String email, required bool autoGenerate, String? password,});
  Future<void> deleteStudent({required String id});
}
