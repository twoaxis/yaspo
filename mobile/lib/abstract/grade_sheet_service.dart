import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';

abstract class GradeSheetService {
  Future<List<GradeSheet>> getGradeSheets();

  Future<GradeSheet> addGradeSheet(String name, bool visible);

  Future<void> deleteGradeSheet(String gradeSheetId);

  Future<void> updateGradeSheetVisibility(String gradeSheetId, bool visible);

  Future<List<GradeSheetRecord>> getRecords(String gradeSheetId);

  Future<GradeSheetRecord> addStudentRecord(
    String studentId,
    String gradeSheetId,
    String grade,
  );

  Future<void> deleteStudentRecord(String studentRecordId, String gradeSheetId);

  Future<void> updateStudentRecord(
    String studentRecordId,
    String gradeSheetId,
    String grade,
  );
}
