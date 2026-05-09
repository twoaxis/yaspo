import 'package:collection/collection.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_mobile/model/student/student.dart';

class StudentCubit extends Cubit<List<Student>> {
  StudentCubit() : super([]);

  void setStudents(List<Student> students) {
    emit(students);
  }

  void addStudent(Student newStudent) {
    emit([...state, newStudent]);
  }

  void bulkImportStudents(List<Student> newStudents) {
    emit([...state, ...newStudents]);
  }

  void deleteStudent(String id) {
    emit(state.where((student) => student.id != id).toList());
  }

  Student? getStudentById(String studentId) {
    return state.firstWhereOrNull((s) => s.id == studentId);
  }

  void clearStudents() {
    emit([]);
  }

  void updateStudent(Student updatedStudent) {
    emit(
      state
          .map(
            (student) =>
                student.id == updatedStudent.id ? updatedStudent : student,
          )
          .toList(),
    );
  }
}
