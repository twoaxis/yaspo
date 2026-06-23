class Submission {
  final String id;
  final String quizId;
  final String studentId;
  final String studentName;
  final DateTime submittedAt;
  final int totalScore;
  final bool needsManualGrading;

  Submission({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.studentName,
    required this.submittedAt,
    required this.totalScore,
    this.needsManualGrading = false,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'],
      quizId: json['quizId'],
      studentId: json['studentId'],
      studentName: json['studentName'],
      submittedAt: DateTime.parse(json['submittedAt']),
      totalScore: json['totalScore'],
      needsManualGrading: json['needsManualGrading'] ?? false,
    );
  }
}

class SubmissionAnswer {
  final String questionId;
  final int selectedAnswerIndex;
  final String? writtenAnswer;
  final int? pointsAwarded;

  SubmissionAnswer({
    required this.questionId,
    required this.selectedAnswerIndex,
    this.writtenAnswer,
    this.pointsAwarded,
  });

  factory SubmissionAnswer.fromJson(Map<String, dynamic> json) {
    return SubmissionAnswer(
      questionId: json['questionId'],
      selectedAnswerIndex: json['selectedAnswerIndex'],
      writtenAnswer: json['writtenAnswer'],
      pointsAwarded: json['pointsAwarded'],
    );
  }
}

class SubmissionDetail {
  final String id;
  final String quizId;
  final String studentId;
  final String studentName;
  final DateTime submittedAt;
  final int totalScore;
  final bool needsManualGrading;
  final List<SubmissionAnswer> answers;

  SubmissionDetail({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.studentName,
    required this.submittedAt,
    required this.totalScore,
    this.needsManualGrading = false,
    required this.answers,
  });

  factory SubmissionDetail.fromJson(Map<String, dynamic> json) {
    return SubmissionDetail(
      id: json['id'],
      quizId: json['quizId'],
      studentId: json['studentId'],
      studentName: json['studentName'],
      submittedAt: DateTime.parse(json['submittedAt']),
      totalScore: json['totalScore'],
      needsManualGrading: json['needsManualGrading'] ?? false,
      answers: (json['answers'] as List<dynamic>)
          .map((e) => SubmissionAnswer.fromJson(e))
          .toList(),
    );
  }
}
