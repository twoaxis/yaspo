import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';

abstract class QuizService {
  Future<List<Quiz>> getQuizzes();
  Future<Quiz> getQuiz(String id);
  Future<List<Submission>> getSubmissions(String quizId);
  Future<SubmissionDetail> getSubmission(String quizId, String submissionId);
  Future<String> createQuiz(
    String title,
    bool isPublished,
    DateTime startsAt,
    DateTime endsAt,
    int timeLimitInMinutes,
    List<Question> questions,
  );
  Future<void> updateQuiz(
    String id,
    String title,
    bool isPublished,
    DateTime startsAt,
    DateTime endsAt,
    int timeLimitInMinutes,
    List<Question> questions,
  );
  Future<void> deleteQuiz(String id);

  // Student methods
  Future<Quiz> startQuiz(String quizId);
  Future<QuizResult> submitQuiz(String quizId, List<Map<String, dynamic>> answers);
  Future<QuizResult> getScore(String quizId);
}

class QuizResult {
  final int score;
  final int totalPoints;

  QuizResult({required this.score, required this.totalPoints});

  factory QuizResult.fromJson(Map<String, dynamic> json) {
    return QuizResult(
      score: json['score'] ?? 0,
      totalPoints: json['total_points'] ?? 0,
    );
  }
}
