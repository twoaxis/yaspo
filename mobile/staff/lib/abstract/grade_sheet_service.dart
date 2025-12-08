import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet_record.dart';

abstract class GradeSheetService {
  // Grade Sheets
  Future<List<GradeSheet>> getGradeSheets();
  Future<GradeSheet> addGradeSheet({required String name,required bool visible});
  Future<void> deleteGradeSheet({required String gradeSheetId});
  Future<void> updateGradeSheetVisibility({required String gradeSheetId, required bool visible});
  // Grade Sheet Records
  Future<List<GradeSheetRecord>> getRecords({required String gradeSheetId});
  Future<GradeSheetRecord> addStudentRecord({required String studentId, required String gradeSheetId, required String grade});
  Future<void> deleteStudentRecord({required String studentRecordId, required String gradeSheetId});
  Future<void> updateStudentRecord({required String studentRecordId, required String gradeSheetId, required String grade});
}
