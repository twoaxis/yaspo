import 'package:dio/dio.dart';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/exceptions/student_exception.dart';
import 'package:yaspo_staff/model/student/student.dart';

class RemoteStudentService extends StudentService {
  @override
  Future<List<Student>> getStudents() async {
    final response = await authenticatedDio.get("/students");
    if (response.statusCode == 200) {
      List<Student> students = (response.data as List)
          .map((e) => Student.fromJson(e))
          .toList();
      return students;
    }
    return [];
  }

  @override
  Future<Student> addStudent({
    required String name,
    required String email,
    required bool autoGenerate,
    String? password,
  }) async {
    final Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogeneratePassword': autoGenerate,
    };
    if (!autoGenerate) data['password'] = password;
    try {
      final response = await authenticatedDio.put('/students', data: data);
      if (response.statusCode == 200) {
        return Student(id: response.data["student_id"], name: name);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
    return Student.empty();
  }

  @override
  Future<void> deleteStudent({required String id}) async {
    final response = await authenticatedDio.delete('/students/$id');

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to delete student');
    }
  }
}
