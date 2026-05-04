import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/grade_sheets/grade_sheet_record.dart';

class GradeSheetRecordCubit extends Cubit<List<GradeSheetRecord>> {
  GradeSheetRecordCubit() : super([]);

  void setGradeSheetRecords(List<GradeSheetRecord> records) {
    emit(records);
  }

  void addStudentRecord(GradeSheetRecord newRecord) {
    emit([...state, newRecord]);
  }

  void bulkImportRecords(List<GradeSheetRecord> newRecords) {
    emit([...state, ...newRecords]);
  }

  void deleteStudentRecord(String recordId) {
    emit(state.where((record) => record.id != recordId).toList());
  }

  void updateStudentRecord(GradeSheetRecord updatedRecord) {
    var newList = state.map((record) {
      if (record.id == updatedRecord.id) {
        return updatedRecord;
      }
      return record;
    }).toList();

    emit(newList);
  }
}
