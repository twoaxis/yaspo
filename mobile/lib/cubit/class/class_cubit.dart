import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';

class ClassCubit extends Cubit<List<ClassModel>> {
  ClassCubit() : super([]);

  void setClasses(List<ClassModel> classes) {
    emit(classes);
  }

  void addClass(ClassModel newClass) {
    emit([...state, newClass]);
  }

  void deleteClass(String classId) {
    emit(state.where((cls) => cls.id != classId).toList());
  }

  void updateClass(ClassModel updatedClass) {
    emit(
      state.map((cls) => cls.id == updatedClass.id ? updatedClass : cls).toList(),
    );
  }

  void clearClasses() {
    emit([]);
  }
}
