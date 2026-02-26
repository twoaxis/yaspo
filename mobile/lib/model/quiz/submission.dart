class Submission {
  final String id;
  final String quizId;
  final String studentId;
  final String studentName;
  final DateTime submittedAt;
  final int totalScore;

  Submission({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.studentName,
    required this.submittedAt,
    required this.totalScore,
  });

  factory Submission.fromJson(Map<String, dynamic> json) {
    return Submission(
      id: json['id'],
      quizId: json['quizId'],
      studentId: json['studentId'],
      studentName: json['studentName'],
      submittedAt: DateTime.parse(json['submittedAt']),
      totalScore: json['totalScore'],
    );
  }
}

class SubmissionAnswer {
  final String questionId;
  final int selectedAnswerIndex;

  SubmissionAnswer({
    required this.questionId,
    required this.selectedAnswerIndex,
  });

  factory SubmissionAnswer.fromJson(Map<String, dynamic> json) {
    return SubmissionAnswer(
      questionId: json['questionId'],
      selectedAnswerIndex: json['selectedAnswerIndex'],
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
  final List<SubmissionAnswer> answers;

  SubmissionDetail({
    required this.id,
    required this.quizId,
    required this.studentId,
    required this.studentName,
    required this.submittedAt,
    required this.totalScore,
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
      answers: (json['answers'] as List<dynamic>)
          .map((e) => SubmissionAnswer.fromJson(e))
          .toList(),
    );
  }
}
