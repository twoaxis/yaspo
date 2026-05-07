import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/quiz_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/quiz_exception.dart';
import 'package:yaspo_mobile/model/quiz/question.dart';
import 'package:yaspo_mobile/model/quiz/quiz.dart';
import 'package:yaspo_mobile/model/quiz/submission.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteQuizService implements QuizService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
  final String _cacheKey = 'quizzes';

  @override
  Future<List<Quiz>> getQuizzes([String classId = 'single']) async {
    String cacheKey = '${_cacheKey}_$classId';
    try {
      var response = await authenticatedDio.get('/classes/$classId/quizzes');
      if (response.statusCode == 200) {
        var data = response.data as List;
        await _cache.cacheData(cacheKey, data);
        return data.map((e) => Quiz.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Quiz.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<Quiz> getQuiz(String id, [String classId = 'single']) async {
    String cacheKey = '${_cacheKey}_${classId}_$id';
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$id',
      );
      if (response.statusCode == 200) {
        await _cache.cacheData(cacheKey, response.data);
        return Quiz.fromJson(response.data);
      }
      throw QuizNotFound();
    } catch (e) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return Quiz.fromJson(Map<String, dynamic>.from(cachedData));
      }
      if (e is DioException && e.response?.statusCode == 404) {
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
    var cacheKey = '${_cacheKey}_${classId}_${quizId}_submissions';
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$quizId/submissions',
      );
      if (response.statusCode == 200) {
        var data = response.data as List;
        await _cache.cacheData(cacheKey, data);
        return data.map((e) => Submission.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Submission.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<SubmissionDetail> getSubmission(
    String quizId,
    String submissionId, [
    String classId = 'single',
  ]) async {
    var cacheKey = '${_cacheKey}_${classId}_${quizId}_submission_$submissionId';
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$quizId/submissions/$submissionId',
      );
      if (response.statusCode == 200) {
        await _cache.cacheData(cacheKey, response.data);
        return SubmissionDetail.fromJson(response.data);
      }
      throw Exception('Failed to load submission');
    } catch (e) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return SubmissionDetail.fromJson(Map<String, dynamic>.from(cachedData));
      }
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
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    var data = {
      'title': title,
      'is_published': isPublished,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt.toIso8601String(),
      'time_limit_in_minutes': timeLimitInMinutes,
      'questions': questions.map((e) => e.toJson()).toList(),
    };

    if (!await _connectivity.hasInternet()) {
      String tempId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
      int totalPoints = questions.fold(0, (sum, q) => sum + q.points);
      
      var optimistic = Quiz(
        id: tempId,
        title: title,
        totalPoints: totalPoints,
        isPublished: isPublished,
        startsAt: startsAt,
        endsAt: endsAt,
        timeLimitInMinutes: timeLimitInMinutes,
        questions: questions,
        isPending: true,
      );

      var cachedData = await _cache.getCachedData(cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(optimistic.toJson());
      await _cache.cacheData(cacheKey, list);

      await GetIt.I<OfflineSyncService>().enqueueRequest(
        OfflineSyncRequest(
          tempId: tempId,
          method: 'PUT',
          url: '/classes/$classId/quizzes',
          data: data,
          entityType: 'quiz',
          classId: classId,
        ),
      );

      return tempId;
    }

    try {
      var response = await authenticatedDio.put(
        '/classes/$classId/quizzes',
        data: data,
      );
      if (response.statusCode == 201) {
        String id = response.data['id'];
        int totalPoints = questions.fold(0, (sum, q) => sum + q.points);

        var cachedData = await _cache.getCachedData(cacheKey);
        List<dynamic> list = cachedData != null ? List.from(cachedData) : [];

        var newQuiz = Quiz(
          id: id,
          title: title,
          totalPoints: totalPoints,
          isPublished: isPublished,
          startsAt: startsAt,
          endsAt: endsAt,
          timeLimitInMinutes: timeLimitInMinutes,
          questions: questions,
        );

        list.add(newQuiz.toJson());
        await _cache.cacheData(cacheKey, list);

        return id;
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
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    var data = {
      'title': title,
      'is_published': isPublished,
      'starts_at': startsAt.toIso8601String(),
      'ends_at': endsAt.toIso8601String(),
      'time_limit_in_minutes': timeLimitInMinutes,
      'questions': questions.map((e) => e.toJson()).toList(),
    };

    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id'] == id);
        if (index != -1) {
          int totalPoints = questions.fold(0, (sum, q) => sum + q.points);
          var item = Map<String, dynamic>.from(list[index]);
          item['title'] = title;
          item['is_published'] = isPublished;
          item['starts_at'] = startsAt.toIso8601String();
          item['ends_at'] = endsAt.toIso8601String();
          item['time_limit_in_minutes'] = timeLimitInMinutes;
          item['total_points'] = totalPoints;
          item['questions'] = questions.map((e) => e.toJson()).toList();
          item['isPending'] = true;
          list[index] = item;
          await _cache.cacheData(cacheKey, list);
        }
      }

      if (!id.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: id,
            method: 'PATCH',
            url: '/classes/$classId/quizzes/$id',
            data: data,
            entityType: 'quiz',
            classId: classId,
          ),
        );
      }
      return;
    }

    try {
      var response = await authenticatedDio.patch(
        '/classes/$classId/quizzes/$id',
        data: data,
      );
      if (response.statusCode == 200) {
        var cachedData = await _cache.getCachedData(cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == id);
          if (index != -1) {
            int totalPoints = questions.fold(0, (sum, q) => sum + q.points);
            var item = Map<String, dynamic>.from(list[index]);
            item['title'] = title;
            item['is_published'] = isPublished;
            item['starts_at'] = startsAt.toIso8601String();
            item['ends_at'] = endsAt.toIso8601String();
            item['time_limit_in_minutes'] = timeLimitInMinutes;
            item['total_points'] = totalPoints;
            item['questions'] = questions.map((e) => e.toJson()).toList();
            list[index] = item;
            await _cache.cacheData(cacheKey, list);
          }
        }
        return;
      }
      throw QuizUpdateFailed();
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
    String cacheKey = '${_cacheKey}_$classId';
    
    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == id);
        await _cache.cacheData(cacheKey, list);
      }

      if (!id.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: id,
            method: 'DELETE',
            url: '/classes/$classId/quizzes/$id',
            data: {},
            entityType: 'quiz',
            classId: classId,
          ),
        );
      }
      return;
    }

    try {
      var response = await authenticatedDio.delete(
        '/classes/$classId/quizzes/$id',
      );
      if (response.statusCode == 200) {
        var cachedData = await _cache.getCachedData(cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          list.removeWhere((e) => e['id'] == id);
          await _cache.cacheData(cacheKey, list);
        }
        return;
      }
      throw Exception('Failed to delete quiz');
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw QuizNotFound();
      }
      rethrow;
    }
  }

  @override
  Future<Quiz> startQuiz(String quizId, [String classId = 'single']) async {
    String cacheKey = '${_cacheKey}_$classId';
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/quizzes/$quizId/start',
      );
      if (response.statusCode == 200) {
        var cachedData = await _cache.getCachedData(cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == quizId);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            item['has_taken'] = true;
            list[index] = item;
            await _cache.cacheData(cacheKey, list);
          }
        }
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
      rethrow;
    }
  }

  @override
  Future<QuizResult> submitQuiz(
    String quizId,
    List<Map<String, dynamic>> answers, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/quizzes/$quizId/submit',
        data: {'answers': answers},
      );
      if (response.statusCode == 200) {
        var cachedData = await _cache.getCachedData(cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == quizId);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            item['has_taken'] = true;
            list[index] = item;
            await _cache.cacheData(cacheKey, list);
          }
        }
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
    var cacheKey = '${_cacheKey}_${classId}_${quizId}_score';
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/quizzes/$quizId/score',
      );
      if (response.statusCode == 200) {
        await _cache.cacheData(cacheKey, response.data);
        return QuizResult.fromJson(response.data);
      }
      throw Exception('Failed to get score');
    } catch (e) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return QuizResult.fromJson(Map<String, dynamic>.from(cachedData));
      }
      rethrow;
    }
  }
}
