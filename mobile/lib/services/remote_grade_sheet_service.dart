import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/grade_sheet_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';

class RemoteGradeSheetService extends GradeSheetService {
  @override
  Future<List<GradeSheet>> getGradeSheets([String classId = 'single']) async {
    var response = await authenticatedDio.get("/classes/$classId/grade-sheets");
    if (response.statusCode == 200) {
      return (response.data as List)
          .map((e) => GradeSheet.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<GradeSheet> addGradeSheet(
    String name,
    bool visible, [
    String classId = 'single',
  ]) async {
    var data = {"name": name, "visible": visible};

    var response = await authenticatedDio.put(
      "/classes/$classId/grade-sheets",
      data: data,
    );

    if (response.statusCode == 201) {
      return GradeSheet(id: response.data["id"], name: name, visible: visible);
    } else {
      throw Exception('Failed to add grade sheet');
    }
  }

  @override
  Future<void> deleteGradeSheet(
    String gradeSheetId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.delete(
        "/classes/$classId/grade-sheets/$gradeSheetId",
      );
      if (response.statusCode == 204) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> updateGradeSheetVisibility(
    String gradeSheetId,
    bool visible, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.post(
        "/classes/$classId/grade-sheets/$gradeSheetId/visible",
        data: {"visible": visible},
      );
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }

  // grade Sheet Records
  @override
  Future<List<GradeSheetRecord>> getRecords(
    String gradeSheetId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/grade-sheets/$gradeSheetId',
      );
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => GradeSheetRecord.fromJson(e))
            .toList();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
    return [];
  }

  @override
  Future<GradeSheetRecord> addStudentRecord(
    String studentId,
    String gradeSheetId,
    String grade, [
    String classId = 'single',
  ]) async {
    var data = {"student_id": studentId, "grade": grade};
    try {
      var response = await authenticatedDio.put(
        '/classes/$classId/grade-sheets/$gradeSheetId/records',
        data: data,
      );
      if (response.statusCode == 201) {
        return GradeSheetRecord(
          id: response.data["id"],
          studentId: studentId,
          grade: grade,
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        log('Status code: ${e.response?.statusCode}');
        rethrow;
      }
    }
    return GradeSheetRecord.empty();
  }

  @override
  Future<List<String>> bulkImportRecords(
    String gradeSheetId,
    List<Map<String, dynamic>> recordsList, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/grade-sheets/$gradeSheetId/records/bulk',
        data: recordsList,
      );

      if (response.statusCode == 201) {
        return (response.data["ids"] as List)
            .map((id) => id.toString())
            .toList();
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else if (e.response?.statusCode == 400) {
        log('Bulk Import Validation Error: ${e.response?.data}');
        rethrow;
      } else {
        log('Bulk Import Error: ${e.response?.statusCode}');
        rethrow;
      }
    }
    return [];
  }

  @override
  Future<void> deleteStudentRecord(
    String gradeSheetId,
    String studentRecordId, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.delete(
        '/classes/$classId/grade-sheets/$gradeSheetId/records/$studentRecordId',
      );
      if (response.statusCode == 204) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }

  @override
  Future<void> updateStudentRecord(
    String studentRecordId,
    String gradeSheetId,
    String grade, [
    String classId = 'single',
  ]) async {
    try {
      var response = await authenticatedDio.patch(
        '/classes/$classId/grade-sheets/$gradeSheetId/records/$studentRecordId',
        data: {"grade": grade},
      );
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw NotGradeSheetFound();
      } else {
        rethrow;
      }
    }
  }
}
