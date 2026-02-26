import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/quiz_result.dart';
import 'package:yaspo_mobile/model/quiz/quiz_session.dart';
import 'package:yaspo_mobile/model/quiz/quiz_submission_answer.dart';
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
  Future<QuizSession> startQuiz(String quizId);
  Future<QuizResult> submitQuiz(String quizId, List<QuizSubmissionAnswer> answers);
  Future<QuizResult> getQuizScore(String quizId);
}
