import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/quiz_exception.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/quiz_session.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';

class RemoteQuizService implements QuizService {
  @override
  Future<List<Quiz>> getQuizzes() async {
    try {
      var response = await authenticatedDio.get('/quizzes');
      if (response.statusCode == 200) {
        return (response.data as List).map((e) => Quiz.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Quiz> getQuiz(String id) async {
    try {
      var response = await authenticatedDio.get('/quizzes/$id');
      if (response.statusCode == 200) {
        return Quiz.fromJson(response.data);
      }
      throw QuizNotFound();
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      rethrow;
    }
  }

  @override
  Future<List<Submission>> getSubmissions(String quizId) async {
    try {
      var response = await authenticatedDio.get('/quizzes/$quizId/submissions');
      if (response.statusCode == 200) {
        return (response.data as List).map((e) => Submission.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SubmissionDetail> getSubmission(String quizId, String submissionId) async {
    try {
      var response = await authenticatedDio.get('/quizzes/$quizId/submissions/$submissionId');
      if (response.statusCode == 200) {
        return SubmissionDetail.fromJson(response.data);
      }
      throw Exception('Failed to load submission');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String> createQuiz(
    String title,
    bool isPublished,
    DateTime startsAt,
    DateTime endsAt,
    int timeLimitInMinutes,
    List<Question> questions,
  ) async {
    var data = {
      'title': title,
      'is_published': isPublished,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt.toIso8601String(),
      'time_limit_in_minutes': timeLimitInMinutes,
      'questions': questions.map((e) => e.toJson()).toList(),
    };

    try {
      var response = await authenticatedDio.put('/quizzes', data: data);
      if (response.statusCode == 201) {
        return response.data['id'];
      }
      throw Exception('Failed to create quiz');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> updateQuiz(
    String id,
    String title,
    bool isPublished,
    DateTime startsAt,
    DateTime endsAt,
    int timeLimitInMinutes,
    List<Question> questions,
  ) async {
    var data = {
      'title': title,
      'is_published': isPublished,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt.toIso8601String(),
      'time_limit_in_minutes': timeLimitInMinutes,
      'questions': questions.map((e) => e.toJson()).toList(),
    };

    try {
      var response = await authenticatedDio.patch('/quizzes/$id', data: data);
      if (response.statusCode != 200) {
        throw QuizUpdateFailed();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      if (e.response?.statusCode == 409) {
        throw QuizUpdateFailed('Quiz cannot be updated');
      }
      rethrow;
    }
  }

  @override
  Future<void> deleteQuiz(String id) async {
    try {
      var response = await authenticatedDio.delete('/quizzes/$id');
      if (response.statusCode != 200) {
        throw Exception('Failed to delete quiz');
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      rethrow;
    }
  }

  @override
  Future<QuizSession> startQuizSession(String quizId) async {
    try {
      var response = await authenticatedDio.post('/quizzes/$quizId/start');
      if (response.statusCode == 200) {
        return QuizSession.fromJson(response.data);
      }
      throw Exception('Failed to start quiz session');
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw QuizAlreadyTaken();
      }
      if (e.response?.statusCode == 403) {
        throw QuizAccessDenied();
      }
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      rethrow;
    }
  }

  @override
  Future<QuizScore> submitQuiz(String quizId, List<Map<String, dynamic>> answers) async {
    try {
      var data = {'answers': answers};
      var response = await authenticatedDio.post('/quizzes/$quizId/submit', data: data);
      if (response.statusCode == 200) {
        return QuizScore.fromJson(response.data);
      }
      throw Exception('Failed to submit quiz');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      if (e.response?.statusCode == 403) {
        throw QuizAccessDenied();
      }
      rethrow;
    }
  }

  @override
  Future<QuizScore> getQuizScore(String quizId) async {
    try {
      var response = await authenticatedDio.get('/quizzes/$quizId/score');
      if (response.statusCode == 200) {
        return QuizScore.fromJson(response.data);
      }
      throw Exception('Failed to get score');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      rethrow;
    }
  }
}
