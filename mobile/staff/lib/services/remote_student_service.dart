import 'dart:developer';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/core/api_network.dart';
import 'package:yaspo_staff/model/student/student.dart';

class RemoteStudentService extends StudentService {
  final ApiClient apiClient = ApiClient();

  @override
  Future<List<Student>> getStudents() async {
    final response = await apiClient.sendAuthorizedRequest(
      method: 'GET',
      url: '/students',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      log(data.toString());
      return data.map((e) => Student.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Student> addStudent({
    required String name,
    required String email,
    bool? autoGenerate,
    String? password,
  }) async {
    final Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogeneratePassword': autoGenerate ?? false,
    };

    if (!(autoGenerate ?? false)) {
      data['password'] = password;
    }

    final response = await apiClient.sendAuthorizedRequest(
      method: 'PUT',
      url: '/students',
      data: data,
    );

    if (response.statusCode == 200) {
      log(response.data.toString());
      return Student(id: response.data["student_id"], name: name);
    } else {
      throw Exception('Failed to add student');
    }
  }


  @override
  Future<void> deleteStudent({required String id}) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: 'DELETE',
      url: '/students/$id',
    );

    if (response.statusCode == 200) {
      log('Student deleted: $id');
    } else {
      throw Exception('Failed to delete student');
    }
  }
}
