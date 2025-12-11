import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';

abstract class GradeSheetService {
  Future<List<GradeSheet>> getGradeSheets();
}
