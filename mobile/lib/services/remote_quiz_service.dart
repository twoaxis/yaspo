import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/quiz_exception.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';

class RemoteQuizService implements QuizService {
  @override
  Future<List<Quiz>> getQuizzes([String classId = 'single']) async {
    try {
      var response = await authenticatedDio.get('/classes/$classId/quizzes');
      if (response.statusCode == 200) {
        return (response.data as List).map((e) => Quiz.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Quiz> getQuiz(String id, [String classId = 'single']) async {
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$id',
      );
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
  Future<List<Submission>> getSubmissions(
    String quizId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$quizId/submissions',
      );
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => Submission.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<SubmissionDetail> getSubmission(
    String quizId,
    String submissionId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$quizId/submissions/$submissionId',
      );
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
    List<Question> questions, [
    bool autoGrade = false,
    bool showMarksAtEnd = true,
    String classId = 'single',
  ]) async {
    var data = {
      'title': title,
      'is_published': isPublished,
      'starts_at': startsAt.toUtc().toIso8601String(),
      'ends_at': endsAt.toUtc().toIso8601String(),
      'time_limit_in_minutes': timeLimitInMinutes,
      'auto_grade': autoGrade,
      'show_marks_at_end': showMarksAtEnd,
      'questions': questions.map((e) => e.toJson()).toList(),
    };

    try {
      var response = await authenticatedDio.put(
        '/classes/$classId/quizzes',
        data: data,
      );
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
    List<Question> questions, [
    bool autoGrade = false,
    bool showMarksAtEnd = true,
    String classId = 'single',
  ]) async {
    var data = {
      'title': title,
      'is_published': isPublished,
      'starts_at': startsAt.toUtc().toIso8601String(),
      'ends_at': endsAt.toUtc().toIso8601String(),
      'time_limit_in_minutes': timeLimitInMinutes,
      'auto_grade': autoGrade,
      'show_marks_at_end': showMarksAtEnd,
      'questions': questions.map((e) => e.toJson()).toList(),
    };

    try {
      var response = await authenticatedDio.patch(
        '/classes/$classId/quizzes/$id',
        data: data,
      );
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
  Future<void> deleteQuiz(String id, [String classId = 'single']) async {
    try {
      var response = await authenticatedDio.delete(
        '/classes/$classId/quizzes/$id',
      );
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
  Future<void> gradeSubmission(
    String quizId,
    String submissionId,
    Map<String, int> grades, [
    String classId = 'single',
  ]) async {
    try {
      await authenticatedDio.post(
        '/classes/$classId/quizzes/$quizId/submissions/$submissionId/grade',
        data: {'grades': grades},
      );
    } catch (e) {
      throw Exception('Failed to save grades');
    }
  }

  @override
  Future<Quiz> startQuiz(String quizId, [String classId = 'single']) async {
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/quizzes/$quizId/start',
      );
      if (response.statusCode == 200) {
        return Quiz.fromJson(response.data);
      }
      throw Exception('Failed to start quiz');
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw Exception('Quiz already taken');
      }
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      if (e.response?.statusCode == 400 && e.response?.data?['error'] != null) {
        throw Exception(e.response!.data['error']);
      }
      rethrow;
    }
  }

  @override
  Future<QuizResult> submitQuiz(
    String quizId,
    List<Map<String, dynamic>> answers, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/quizzes/$quizId/submit',
        data: {'answers': answers},
      );
      if (response.statusCode == 200) {
        return QuizResult.fromJson(response.data);
      }
      throw Exception('Failed to submit quiz');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<QuizResult> getScore(
    String quizId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$quizId/score',
      );
      if (response.statusCode == 200) {
        return QuizResult.fromJson(response.data);
      }
      throw Exception('Failed to get score');
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<Question>> generateQuestions(
    String prompt, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/quizzes/generate-questions',
        data: {'prompt': prompt},
      );
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => Question.fromJson(e))
            .toList();
      }
      return [];
    } catch (e) {
      rethrow;
    }
  }
}
