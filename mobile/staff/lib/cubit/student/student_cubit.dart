import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:yaspo_staff/model/student/student.dart';
import 'package:yaspo_staff/services/remote_student_service.dart';

class StudentCubit extends Cubit<List<Student>> {
  StudentCubit() : super([]);

  Future<void> fetchStudents() async {
    final students = await RemoteStudentService().getStudents();
    emit(students);
  }
}
