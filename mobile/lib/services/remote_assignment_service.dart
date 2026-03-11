import 'dart:io';
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/assignment_exception.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';

class RemoteAssignmentService extends AssignmentService {
  final ConnectivityBaseService _connectivity =
      GetIt.I<ConnectivityBaseService>();
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final String _cacheKey = 'assignments';

  @override
  Future<List<Assignment>> getAssignment([String classId = 'single']) async {
    var response = await authenticatedDio.get("/classes/$classId/assignments");
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => Assignment.fromJson(e)).toList();
  Future<List<Assignment>> getAssignment() async {
    try {
      var response = await authenticatedDio.get("/assignments");
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(_cacheKey, data);
        return data.map((e) => Assignment.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(_cacheKey);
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
    String author,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    var response = await authenticatedDio.put(
      "/assignments",
      data: {
    String title,
    String description,
    int maxGrade,
    String dueDate,
    String author, [
    String classId = 'single',
  ]) async {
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

      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(newAssignment.toJson());
      await _cache.cacheData(_cacheKey, list);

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
  Future deleteAssignment(String assignmentId) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }
    var response = await authenticatedDio.delete("/classes/$classId/assignments/$assignmentId");

    if (response.statusCode == 204) {
      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == assignmentId);
        await _cache.cacheData(_cacheKey, list);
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
    String assignmentId,
    String title,
    String description,
    int maxGrade,
    String dueDate,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    var data = {
      "title": title,
      "description": description,
      "max_grade": maxGrade,
      "due_date": dueDate,
    };

    try {
      var response = await authenticatedDio.post(
        "/classes/$classId/assignments/$assignmentId",
        data: data,
      );
      if (response.statusCode == 200) {
        // Update Cache
        var cachedData = await _cache.getCachedData(_cacheKey);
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
            await _cache.cacheData(_cacheKey, list);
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
  Future<void> submitAssignment(
    String assignmentId,
    String filePath,
    int size,
    String mimeType,
    void Function(int, int) onProgress,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    var response = await authenticatedDio.put(
      "/assignments/$assignmentId/submissions",
      data: {"size": size.toString(), "type": mimeType},
      "/classes/$classId/assignments/$assignmentId/submissions",
      data: {"size": size.toString(), "type": mimeType},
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
      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id'] == assignmentId);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          item['submitted'] = true;
          list[index] = item;
          await _cache.cacheData(_cacheKey, list);
        }
      }
      return;
    }
    throw Exception('Failed to confirm submission');
    if (confirmResponse.statusCode != 200) {
      throw Exception('Failed to confirm submission');
    }
  }
}
