import 'dart:developer';
import 'package:yaspo_staff/abstract/student_services.dart';
import 'package:yaspo_staff/core/api_network.dart';
import 'package:yaspo_staff/core/api_url.dart';
import 'package:yaspo_staff/model/student/student.dart';

class RemoteStudentService extends StudentService {
  final ApiClient apiClient = ApiClient();

  @override
  Future<List<Student>> getStudents() async {
    final response = await apiClient.sendAuthorizedRequest(
      method: 'GET',
      url: '$baseUrl/students',
    );

    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      log(data.toString());
      return data.map((e) => Student.fromJson(e)).toList();
    }
    return [];
  }
}
