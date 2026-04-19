import 'package:flutter_bloc/flutter_bloc.dart';

class AssignedClassCubit extends Cubit<Set<String>> {
  AssignedClassCubit() : super({});

  void setAssignments(Iterable<String> ids) {
    emit(Set.from(ids));
  }

  void addAssignments(Iterable<String> ids) {
    emit({...state, ...ids});
  }

  void removeAssignments(Iterable<String> ids) {
    var newState = Set<String>.from(state);
    newState.removeAll(ids);
    emit(newState);
  }
}
