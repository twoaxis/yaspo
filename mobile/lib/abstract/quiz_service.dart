import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';

abstract class QuizService {
  Future<List<Quiz>> getQuizzes();
  Future<Quiz> getQuiz(String id);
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
}
