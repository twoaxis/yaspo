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

  void deleteStudentRecord(String recordId) {
    emit(state.where((record) => record.id != recordId).toList());
  }

  void updateStudentRecord(GradeSheetRecord updatedRecord) {
    final newList = state.map((record) {
      if (record.id == updatedRecord.id) {
        return updatedRecord;
      }
      return record;
    }).toList();

    emit(newList);
  }
}
