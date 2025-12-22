import 'package:yaspo_staff/model/student/student.dart';

String getStudentNameById(String studentId, List<Student> students) {
  final match = students.firstWhere(
        (s) => s.id == studentId,
    orElse: () => Student(id: "", name: "Unknown Student"),
  );
  return match.name;
}
