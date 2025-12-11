import 'package:yaspo_staff/abstract/grade_sheet_service.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';

class RemoteGradeSheet extends GradeSheetService {
  @override
  Future<List<GradeSheet>> getGradeSheets() async {
    final response = await authenticatedDio.get("/grade-sheets");
    if (response.statusCode == 200) {
      List<GradeSheet> gradeSheets = (response.data as List)
          .map((e) => GradeSheet.fromJson(e))
          .toList();
      return gradeSheets;
    }
    return [];
  }
}
