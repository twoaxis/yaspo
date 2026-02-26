import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';
import 'package:yaspo_mobile/model/quiz/quiz_session.dart';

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
  Future<QuizSession> startQuizSession(String quizId);
  Future<QuizScore> submitQuiz(String quizId, List<Map<String, dynamic>> answers);
  Future<QuizScore> getQuizScore(String quizId);
}
