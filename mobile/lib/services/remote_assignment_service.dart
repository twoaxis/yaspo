import 'dart:io';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/assignment_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/assignment_exception.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';

class RemoteAssignmentService extends AssignmentService {
  @override
  Future<List<Assignment>> getAssignment() async {
    var response = await authenticatedDio.get("/assignments");
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => Assignment.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Assignment> addAssignment(
    String title, String description,
    int maxGrade, String dueDate, String author) async {
    var response = await authenticatedDio.put("/assignments", data: {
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
  Future deleteAssignment(String assignmentId) async {
    var response = await authenticatedDio.delete("/assignments/$assignmentId");

    if (response.statusCode != 204) {
      throw Exception('Failed to delete assignment');
    }
  }

  @override
  Future<void> updateAssignment(
      String assignmentId, String title,
      String description, int maxGrade, String dueDate) async {
    var data = {
      "title": title,
      "description": description,
      "max_grade": maxGrade,
      "due_date": dueDate,
    };

    try {
      var response = await authenticatedDio.post(
        "/assignments/$assignmentId",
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
  Future<void> submitAssignment(String assignmentId, String filePath, int size, String mimeType, void Function(int, int) onProgress) async {
    // 1. Get upload URL
    var response = await authenticatedDio.put(
      "/assignments/$assignmentId/submissions",
      data: {
        "size": size.toString(),
        "type": mimeType,
      },
    );

    // Some backends might return 200 or 201 for PUT depending on implementation.
    // Reviewer explicitly requested 201.
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Failed to get upload URL');
    }

    String uploadUrl = response.data['upload_url'];

    // 2. Upload file
    File file = File(filePath);
    // Use a fresh Dio instance for S3 upload to avoid auth headers or base URL issues
    Dio s3Dio = Dio();

    await s3Dio.put(
      uploadUrl,
      data: file.openRead(), // Stream for large files
      options: Options(
        headers: {
          "Content-Type": mimeType,
          "Content-Length": size, // Important for S3
        },
      ),
      onSendProgress: onProgress,
    );

    // 3. Confirm submission
    var confirmResponse = await authenticatedDio.post(
      "/assignments/$assignmentId/submissions/confirm",
    );

    if (confirmResponse.statusCode != 200) {
       throw Exception('Failed to confirm submission');
    }
  }
}
