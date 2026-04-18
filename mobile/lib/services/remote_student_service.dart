import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/student/student.dart';

class RemoteStudentService extends StudentService {
  @override
  Future<List<Student>> getStudents([String classId = 'single']) async {
    var response = await authenticatedDio.get("/classes/$classId/students");
    if (response.statusCode == 200) {
      List<Student> students = (response.data as List)
          .map((e) => Student.fromJson(e))
          .toList();
      return students;
    }
    return [];
  }

  @override
  Future<Student> addStudent(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, [
    String classId = 'single',
  ]) async {
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogenerate_password': autoGenerate,
    };
    if (!autoGenerate) {
      data['password'] = password;
      data["send_instructions"] = sendInstructions;
    }
    try {
      var response = await authenticatedDio.put(
        '/classes/$classId/students',
        data: data,
      );
      if (response.statusCode == 200) {
        return Student(
          id: response.data["student_id"],
          name: name,
          email: email,
          createdAt: DateTime.now().toIso8601String(),
        );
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
  Future<void> deleteStudent(String id, [String classId = 'single']) async {
    var response = await authenticatedDio.delete(
      '/classes/$classId/students/$id',
    );

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to delete student');
    }
  }

  @override
  Future<void> updateStudentInfo(
    String id,
    String name,
    String email, [
    String classId = 'single',
  ]) async {
    Map<String, dynamic> data = {'name': name, 'email': email};
    try {
      var response = await authenticatedDio.patch(
        '/classes/$classId/students/$id',
        data: data,
      );
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetStudentPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, [
    String classId = 'single',
  ]) async {
    Map<String, dynamic> data = {'autogenerate_password': autoGenerate};
    if (!autoGenerate) {
      data['password'] = password;
      data['sendInstructions'] = sendInstructions;
    }
    try {
      var response = await authenticatedDio.post(
        '/classes/$classId/students/$id/password',
        data: data,
      );
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Student> getStudentById(String id, [String classId = 'single']) async {
    try {
      var response = await authenticatedDio.get(
        '/classes/$classId/students/$id',
      );
      if (response.statusCode == 200) {
        return Student.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
    } catch (e) {
      rethrow;
    }
    return Student.empty();
  }
}
