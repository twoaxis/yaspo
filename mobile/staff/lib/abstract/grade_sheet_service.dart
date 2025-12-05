import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet_record.dart';

abstract class GradeSheetService {
  Future<List<GradeSheet>> getGradeSheets();
  Future<GradeSheet> addGradeSheet({required String name,required bool visible});
  Future<List<GradeSheetRecord>> getRecords({required String gradeSheetId});
  Future<GradeSheetRecord> addStudentRecord({required String studentId, required String gradeSheetId, required String grade});
}
