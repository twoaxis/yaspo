import 'package:yaspo_mobile/model/student/student.dart';

String getStudentNameById(String studentId, List<Student> students) {
  var match = students.firstWhere(
    (s) => s.id == studentId,
    orElse: () => Student(id: "", name: "Unknown Student"),
  );
  return match.name;
}
