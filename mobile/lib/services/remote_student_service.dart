import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/student/student.dart';

class RemoteStudentService extends StudentService {
  @override
  Future<List<Student>> getStudents() async {
    var response = await authenticatedDio.get("/students");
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
    bool? sendInstructions,
  ) async {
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
      var response = await authenticatedDio.put('/students', data: data);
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
      rethrow;
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to add student');
  }

  @override
  Future<List<String>> bulkImportStudents(
    List<Map<String, dynamic>> studentsList,
    bool autoGeneratePasswords,
    bool? sendInstructions,
  ) async {
    List<Map<String, dynamic>> dataList = [];
    for (Map<String, dynamic> student in studentsList) {
      Map<String, dynamic> data = {
        'name': student['name'],
        'email': student['email'],
        'autogenerate_password': autoGeneratePasswords,
      };
      if (!autoGeneratePasswords) {
        data['password'] = student['password'];
        data['send_instructions'] = sendInstructions;
      }
      dataList.add(data);
    }
    try {
      var response = await authenticatedDio.post(
        '/students/bulk',
        data: dataList,
      );
      if (response.statusCode == 200) {
        return List<String>.from(response.data['student_ids']);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to bulk import students');
  }

  @override
  Future<void> deleteStudent(String id) async {
    var response = await authenticatedDio.delete('/students/$id');

    if (response.statusCode == 200) {
    } else {
      throw Exception('Failed to delete student');
    }
  }

  @override
  Future<void> updateStudentInfo(String id, String name, String email) async {
    Map<String, dynamic> data = {'name': name, 'email': email};
    try {
      var response = await authenticatedDio.patch('/students/$id', data: data);
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<void> resetStudentPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions,
  ) async {
    Map<String, dynamic> data = {'autogenerate_password': autoGenerate};
    if (!autoGenerate) {
      data['password'] = password;
      data['sendInstructions'] = sendInstructions;
    }
    try {
      var response = await authenticatedDio.post(
        '/students/$id/password',
        data: data,
      );
      if (response.statusCode == 200) {
        return;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<Student> getStudentById(String id) async {
    try {
      var response = await authenticatedDio.get('/students/$id');
      if (response.statusCode == 200) {
        return Student.fromJson(response.data);
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
      rethrow;
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to get student');
  }

  @override
  Future<List<ClassModel>> getStudentClasses(String studentId) async {
    try {
      var response = await authenticatedDio.get('/students/$studentId/classes');
      if (response.statusCode == 200) {
        return (response.data as List)
            .map((e) => ClassModel.fromJson(e))
            .toList();
      }
    } catch (e) {
      rethrow;
    }
    return [];
  }

  @override
  Future<void> assignClassesToStudent(
    String studentId,
    List<String> classIds,
  ) async {
    try {
      var response = await authenticatedDio.post(
        '/students/$studentId/classes',
        data: {'classIds': classIds},
      );
      if (response.statusCode == 200) {
        return;
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to assign classes to student');
  }
}
