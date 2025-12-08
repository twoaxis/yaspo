import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/exceptions/grade_sheet_record_exception.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet_record.dart';

class RemoteGradeSheet extends GradeSheetService {
  // Grade Sheets
  @override
  Future<List<GradeSheet>> getGradeSheets() async {
    final response = await authenticatedDio.get("/grade-sheets");
    if (response.statusCode == 200) {
      return (response.data as List)
          .map((e) => GradeSheet.fromJson(e))
          .toList();
    }
    return [];
  }

  @override
  Future<GradeSheet> addGradeSheet({
    required String name,
    required bool visible,
  }) async {
    final data = {"name": name, "visible": visible};

    final response = await authenticatedDio.put("/grade-sheets", data: data);

    if (response.statusCode == 201) {
      return GradeSheet(id: response.data["id"], name: name, visible: visible);
    } else {
      throw Exception('Failed to add grade sheet');
    }
  }

  @override
  Future<void> deleteGradeSheet({required String gradeSheetId}) async {
    try {
      final response = await authenticatedDio.delete(
        "/grade-sheets/$gradeSheetId",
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
  Future<void> updateGradeSheetVisibility({
    required String gradeSheetId,
    required bool visible,
  }) async {
    try {
      final response = await authenticatedDio.post(
        "/grade-sheets/$gradeSheetId/visible",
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
  Future<List<GradeSheetRecord>> getRecords({
    required String gradeSheetId,
  }) async {
    try {
      final response = await authenticatedDio.get(
        '/grade-sheets/$gradeSheetId',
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
  Future<GradeSheetRecord> addStudentRecord({
    required String studentId,
    required String gradeSheetId,
    required String grade,
  }) async {
    final data = {"student_id": studentId, "grade": grade};
    try {
      final response = await authenticatedDio.put(
        '/grade-sheets/$gradeSheetId/records',
        data: data,
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      if (response.statusCode == 201) {
        return GradeSheetRecord.fromJson(response.data);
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
  Future<void> deleteStudentRecord({
    required String studentRecordId,
    required String gradeSheetId,
  }) async {
    try {
      final response = await authenticatedDio.delete(
        '/grade-sheets/$gradeSheetId/records/$studentRecordId',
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
  Future<void> updateStudentRecord({
    required String studentRecordId,
    required String gradeSheetId,
    required String grade,
  }) async {
    try {
      final response = await authenticatedDio.patch(
        '/grade-sheets/$gradeSheetId/records/$studentRecordId',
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