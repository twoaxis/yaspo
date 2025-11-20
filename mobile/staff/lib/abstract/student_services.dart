import 'package:yaspo_staff/model/student/student.dart';

abstract class StudentService {
  Future<List<Student>> getStudents();
}
