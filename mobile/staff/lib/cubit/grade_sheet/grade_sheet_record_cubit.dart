import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_staff/model/grade_sheets/grade_sheet_record.dart';

class GradeSheetRecordCubit extends Cubit<List<GradeSheetRecord>> {
  GradeSheetRecordCubit() : super([]);

  void setGradeSheetRecords(List<GradeSheetRecord> records) {
    emit(records);
  }

  void addStudentRecord(GradeSheetRecord newRecord) {
    emit([...state, newRecord]);
  }
}