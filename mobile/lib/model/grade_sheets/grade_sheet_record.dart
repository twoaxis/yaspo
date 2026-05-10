class GradeSheetRecord {
  final String id;
  final String studentId;
  final String grade;

  GradeSheetRecord({
    required this.id,
    required this.studentId,
    required this.grade,
  });

  factory GradeSheetRecord.fromJson(Map<String, dynamic> json) {
    return GradeSheetRecord(
      id: json['id'],
      studentId: json['student_id'],
      grade: json['grade'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'grade': grade,
    };
  }

  factory GradeSheetRecord.empty() {
    return GradeSheetRecord(studentId: "", grade: "grade", id: "");
  }
}
