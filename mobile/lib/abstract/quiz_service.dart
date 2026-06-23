import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';

abstract class QuizService {
  Future<List<Quiz>> getQuizzes([String classId = 'single']);
  Future<Quiz> getQuiz(String id, [String classId = 'single']);
  Future<List<Submission>> getSubmissions(
    String quizId, [
    String classId = 'single',
  ]);
  Future<SubmissionDetail> getSubmission(
    String quizId,
    String submissionId, [
    String classId = 'single',
  ]);
  Future<String> createQuiz(
    String title,
    bool isPublished,
    DateTime startsAt,
    DateTime endsAt,
    int timeLimitInMinutes,
    List<Question> questions, [
    bool autoGrade = false,
    bool showMarksAtEnd = true,
    String classId = 'single',
  ]);
  Future<void> updateQuiz(
    String id,
    String title,
    bool isPublished,
    DateTime startsAt,
    DateTime endsAt,
    int timeLimitInMinutes,
    List<Question> questions, [
    bool autoGrade = false,
    bool showMarksAtEnd = true,
    String classId = 'single',
  ]);
  Future<void> deleteQuiz(String id, [String classId = 'single']);
  Future<void> gradeSubmission(
    String quizId,
    String submissionId,
    Map<String, int> grades, [
    String classId = 'single',
  ]);

  // Student methods
  Future<Quiz> startQuiz(String quizId, [String classId = 'single']);
  Future<QuizResult> submitQuiz(
    String quizId,
    List<Map<String, dynamic>> answers, [
    String classId = 'single',
  ]);
  Future<QuizResult> getScore(String quizId, [String classId = 'single']);
  Future<List<Question>> generateQuestions(
    String prompt, [
    String classId = 'single',
  ]);
}

class QuizResult {
  final int? score;
  final int totalPoints;
  final bool needsManualGrading;

  QuizResult({
    this.score,
    required this.totalPoints,
    this.needsManualGrading = false,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      score: json['score'],
      totalPoints: json['total_points'] ?? 0,
      needsManualGrading: json['needsManualGrading'] ?? false,
    );
  }
}
