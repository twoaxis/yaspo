import 'package:yaspo_mobile/model/student/student.dart';

abstract class StudentService {
  Future<List<Student>> getStudents([String classId = 'single']);

  Future<Student> addStudent(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, [
    String classId = 'single',
  ]);

  Future<void> deleteStudent(String id, [String classId = 'single']);

  Future<void> updateStudentInfo(String id, String name, String email, [String classId = 'single']);

  Future<void> resetStudentPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, [
    String classId = 'single',
  ]);

  Future<Student> getStudentById(String id, [String classId = 'single']);
}
