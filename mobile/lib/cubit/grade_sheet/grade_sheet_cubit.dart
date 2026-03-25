import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet.dart';

class GradeSheetCubit extends Cubit<List<GradeSheet>> {
  GradeSheetCubit() : super([]);

  void setGradeSheets(List<GradeSheet> gradeSheets) {
    emit(gradeSheets);
  }

  void addGradeSheet(GradeSheet newGradeSheet) {
    emit([...state, newGradeSheet]);
  }

  void removeGradeSheet(String gradeSheetId) {
    emit(state.where((sheet) => sheet.id != gradeSheetId).toList());
  }

  void updateGradeSheetVisibility(String gradeSheetId, bool visible) {
    var updatedSheets = state.map((sheet) {
      if (sheet.id == gradeSheetId) {
        return GradeSheet(
          id: sheet.id,
          name: sheet.name,
          visible: visible,
          grade: sheet.grade,
        );
      }
      return sheet;
    }).toList();
    emit(updatedSheets);
  }
}
