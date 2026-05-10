class AssignmentSubmission {
  final String id;
  final String studentId;
  final String studentName;
  final DateTime submittedAt;
  final int? grade;

  AssignmentSubmission({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.submittedAt,
    this.grade,
  });

  factory AssignmentSubmission.fromJson(Map<String, dynamic> json) {
    return AssignmentSubmission(
      id: json['id'],
      studentId: json['studentId'],
      studentName: json['studentName'],
      submittedAt: DateTime.parse(json['submittedAt']),
      grade: json['grade'],
    );
  }
}
