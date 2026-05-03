import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/student/student.dart';

abstract class StudentService {
  Future<List<Student>> getStudents();

  Future<Student> addStudent(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions,
  );

  Future<List<String>> bulkImportStudents(
    List<Map<String, dynamic>> studentsList,
    bool autoGeneratePasswords,
    bool? sendInstructions,
  );

  Future<void> deleteStudent(String id);

  Future<void> updateStudentInfo(String id, String name, String email);

  Future<void> resetStudentPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions,
  );

  Future<Student> getStudentById(String id);

  Future<List<ClassModel>> getStudentClasses(String studentId);

  Future<void> assignClassesToStudent(String studentId, List<String> classIds);
}
