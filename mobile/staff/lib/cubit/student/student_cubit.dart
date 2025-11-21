import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/model/student/student.dart';

class StudentCubit extends Cubit<List<Student>> {
  StudentCubit() : super([]);

  Future<void> fetchStudents() async {
    final students = await GetIt.I<StudentService>().getStudents();
    emit(students);
  }

  Future<void> addStudent({
    required String name,
    required String email,
    bool? autoGenerate,
    String? password,
  }) async {
    final newStudent = await GetIt.I<StudentService>().addStudent(
      name: name,
      email: email,
      autoGenerate: autoGenerate,
      password: password,
    );

    emit([...state, newStudent]);
  }

  Future<void> deleteStudent({required String id}) async {
    await GetIt.I<StudentService>().deleteStudent(id: id);
    emit(state.where((student) => student.id != id).toList());
  }
}
