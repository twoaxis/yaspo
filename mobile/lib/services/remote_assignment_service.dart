import 'dart:io';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/assignment_exception.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteAssignmentService extends AssignmentService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
  final String _cacheKey = 'assignments';

  @override
  Future<List<Assignment>> getAssignment([String classId = 'single']) async {
    String cacheKey = '${_cacheKey}_$classId';
    try {
      var response = await authenticatedDio.get(
        "/classes/$classId/assignments",
      );
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(cacheKey, data);
        return data.map((e) => Assignment.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Assignment.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<Assignment> addAssignment(
    String title,
    String description,
    int maxGrade,
    String dueDate,
    String author, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    
    if (!await _connectivity.hasInternet()) {
      String tempId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
      var optimistic = Assignment(
        id: tempId,
        title: title,
        description: description,
        author: author,
        maxGrade: maxGrade,
        dueDate: dueDate,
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
          url: "/classes/$classId/assignments",
          data: {
            "title": title,
            "description": description,
            "max_grade": maxGrade,
            "due_date": dueDate,
          },
          entityType: 'assignment',
          classId: classId,
        ),
      );

      return optimistic;
    }

    var response = await authenticatedDio.put(
      "/classes/$classId/assignments",
      data: {
        "title": title,
        "description": description,
        "max_grade": maxGrade,
        "due_date": dueDate,
      },
    );

    if (response.statusCode == 201) {
      var data = response.data;

      var newAssignment = Assignment(
        id: data['id'],
        title: title,
        description: description,
        maxGrade: maxGrade,
        dueDate: dueDate,
        author: author,
      );

      var cachedData = await _cache.getCachedData(cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(newAssignment.toJson());
      await _cache.cacheData(cacheKey, list);

      return newAssignment;
    } else {
      throw Exception('Failed to add assignment');
    }
  }

  @override
  Future deleteAssignment(
    String assignmentId, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    
    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == assignmentId);
        await _cache.cacheData(cacheKey, list);
      }

      if (!assignmentId.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: assignmentId,
            method: 'DELETE',
            url: "/classes/$classId/assignments/$assignmentId",
            data: {},
            entityType: 'assignment',
            classId: classId,
          ),
        );
      }
      return;
    }

    var response = await authenticatedDio.delete(
      "/classes/$classId/assignments/$assignmentId",
    );

    if (response.statusCode == 204) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == assignmentId);
        await _cache.cacheData(cacheKey, list);
      }
    } else {
      throw Exception('Failed to delete assignment');
    }
  }

  @override
  Future<void> updateAssignment(
    String assignmentId,
    String title,
    String description,
    int maxGrade,
    String dueDate, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    var data = {
      "title": title,
      "description": description,
      "max_grade": maxGrade,
      "due_date": dueDate,
    };

    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id'] == assignmentId);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          item['title'] = title;
          item['description'] = description;
          item['max_grade'] = maxGrade;
          item['due_date'] = dueDate;
          item['isPending'] = true;
          list[index] = item;
          await _cache.cacheData(cacheKey, list);
        }
      }

      if (!assignmentId.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: assignmentId,
            method: 'POST',
            url: "/classes/$classId/assignments/$assignmentId",
            data: data,
            entityType: 'assignment',
            classId: classId,
          ),
        );
      }
      return;
    }

    try {
      var response = await authenticatedDio.post(
        "/classes/$classId/assignments/$assignmentId",
        data: data,
      );
      if (response.statusCode == 200) {
        var cachedData = await _cache.getCachedData(cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == assignmentId);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            item['title'] = title;
            item['description'] = description;
            item['max_grade'] = maxGrade;
            item['due_date'] = dueDate;
            list[index] = item;
            await _cache.cacheData(cacheKey, list);
          }
        }
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw AssignmentNotFound;
      }
      rethrow;
    }
  }

  @override
  Future<void> submitAssignment(
    String assignmentId,
    String filePath,
    int size,
    String mimeType,
    void Function(int, int) onProgress, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';

    var response = await authenticatedDio.put(
      data: {"size": size.toString(), "type": mimeType},
      "/classes/$classId/assignments/$assignmentId/submissions",
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to get upload URL');
    }

    String uploadUrl = response.data['upload_url'];

    File file = File(filePath);
    Dio s3Dio = Dio();

    await s3Dio.put(
      uploadUrl,
      data: file.openRead(),
      options: Options(
        headers: {"Content-Type": mimeType, "Content-Length": size},
      ),
      onSendProgress: onProgress,
    );

    var confirmResponse = await authenticatedDio.post(
      "/classes/$classId/assignments/$assignmentId/submissions/confirm",
    );

    if (confirmResponse.statusCode == 200) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id'] == assignmentId);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          item['submitted'] = true;
          list[index] = item;
          await _cache.cacheData(cacheKey, list);
        }
      }
      return;
    }
    if (confirmResponse.statusCode != 200) {
      throw Exception('Failed to confirm submission');
    }
  }
}
