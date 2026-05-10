import 'dart:io';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/assignment_exception.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';
import 'package:yaspo_mobile/model/assignment/assignment_submission.dart';

class RemoteAssignmentService extends AssignmentService {
  @override
  Future<List<Assignment>> getAssignment([String classId = 'single']) async {
    var response = await authenticatedDio.get("/classes/$classId/assignments");
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => Assignment.fromJson(e)).toList();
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

      return Assignment(
        id: data['id'],
        title: title,
        description: description,
        maxGrade: maxGrade,
        dueDate: dueDate,
        author: author,
      );
    } else {
      throw Exception('Failed to add assignment');
    }
  }

  @override
  Future deleteAssignment(
    String assignmentId, [
    String classId = 'single',
  ]) async {
    var response = await authenticatedDio.delete("/classes/$classId/assignments/$assignmentId");

    if (response.statusCode != 204) {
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
      if (response.statusCode == 200) return;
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
    var response = await authenticatedDio.put(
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

    if (confirmResponse.statusCode != 200) {
      throw Exception('Failed to confirm submission');
    }
  }

  @override
  Future<List<AssignmentSubmission>> getAssignmentSubmissions(
    String assignmentId, [
    String classId = 'single',
  ]) async {
    var response = await authenticatedDio.get(
      "/classes/$classId/assignments/$assignmentId/submissions",
    );
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => AssignmentSubmission.fromJson(e)).toList();
    }
    return [];
  }
}
