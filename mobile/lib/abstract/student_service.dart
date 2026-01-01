import 'package:yaspo_mobile/model/student/student.dart';

abstract class StudentService {
  Future<List<Student>> getStudents();

  Future<Student> addStudent(
    String name,
    String email,
    bool autoGenerate,
    String? password,
  );

  Future<void> deleteStudent(String id);
}
