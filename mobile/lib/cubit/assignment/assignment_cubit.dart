import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/assignment/assignment.dart';

class AssignmentCubit extends Cubit<List<Assignment>> {
  AssignmentCubit() : super([]);

  void setAssignments(List<Assignment> assignments) {
    emit(assignments);
  }

  void updateAssignment(Assignment assignment) {
    var index = state.indexWhere((a) => a.id == assignment.id);
    if (index != -1) {
      var newList = List<Assignment>.from(state);
      newList[index] = assignment;
      emit(newList);
    }
  }
}
