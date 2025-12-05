import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet.dart';

class GradeSheetCubit extends Cubit<List<GradeSheet>> {
  GradeSheetCubit() : super([]);

  void setGradeSheets(List<GradeSheet> gradeSheets) {
    emit(gradeSheets);
  }

  void addGradeSheet(GradeSheet newGradeSheet) {
    emit([...state, newGradeSheet]);
  }
}
