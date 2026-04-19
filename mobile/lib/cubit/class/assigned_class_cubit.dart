import 'package:flutter_bloc/flutter_bloc.dart';

class AssignedClassCubit extends Cubit<Set<String>> {
  AssignedClassCubit() : super({});

  void setAssignedClasses(Iterable<String> ids) {
    emit(Set.from(ids));
  }

  void addAssignedClasses(Iterable<String> ids) {
    emit({...state, ...ids});
  }

  void removeAssignedClasses(Iterable<String> ids) {
    var newState = Set<String>.from(state);
    newState.removeAll(ids);
    emit(newState);
  }
}
