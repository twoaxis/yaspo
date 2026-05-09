import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';

abstract class GradeSheetService {
  Future<List<GradeSheet>> getGradeSheets([String classId = 'single']);

  Future<GradeSheet> addGradeSheet(
    String name,
    bool visible, [
    String classId = 'single',
  ]);

  Future<void> deleteGradeSheet(
    String gradeSheetId, [
    String classId = 'single',
  ]);

  Future<void> updateGradeSheetVisibility(
    String gradeSheetId,
    bool visible, [
    String classId = 'single',
  ]);

  Future<List<GradeSheetRecord>> getRecords(
    String gradeSheetId, [
    String classId = 'single',
  ]);

  Future<GradeSheetRecord> addStudentRecord(
    String studentId,
    String gradeSheetId,
    String grade, [
    String classId = 'single',
  ]);

  Future<List<String>> bulkImportRecords(
    String gradeSheetId,
    List<Map<String, dynamic>> recordsList, [
    String classId = 'single',
  ]);

  Future<void> deleteStudentRecord(
    String studentRecordId,
    String gradeSheetId, [
    String classId = 'single',
  ]);

  Future<void> updateStudentRecord(
    String studentRecordId,
    String gradeSheetId,
    String grade, [
    String classId = 'single',
  ]);
}
