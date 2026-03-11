import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';

class RemoteStudentService extends StudentService {
  final ConnectivityBaseService _connectivity =
      GetIt.I<ConnectivityBaseService>();
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final String _cacheKey = 'students';

  @override
  Future<List<Student>> getStudents() async {
    try {
      var response = await authenticatedDio.get("/students");
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(_cacheKey, data);
        return data.map((e) => Student.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Student.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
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
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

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
        var newStudent = Student(
          id: response.data["student_id"],
          name: name,
          email: email,
          createdAt: DateTime.now().toIso8601String(),
        );

        // Update Cache
        var cachedData = await _cache.getCachedData(_cacheKey);
        List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
        list.add(newStudent.toJson());
        await _cache.cacheData(_cacheKey, list);

        return newStudent;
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
    } catch (e) {
      rethrow;
    }
    return [];
  }

  @override
  Future<void> deleteStudent(String id) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    var response = await authenticatedDio.delete('/students/$id');

    if (response.statusCode == 200) {
      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == id);
        await _cache.cacheData(_cacheKey, list);
      }
    } else {
      throw Exception('Failed to delete student');
    }
  }

  @override
  Future<void> updateStudentInfo(String id, String name, String email) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

    Map<String, dynamic> data = {'name': name, 'email': email};
    try {
      var response = await authenticatedDio.patch('/students/$id', data: data);
      if (response.statusCode == 200) {
        // Update Cache
        var cachedData = await _cache.getCachedData(_cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == id);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            item['name'] = name;
            item['email'] = email;
            list[index] = item;
            await _cache.cacheData(_cacheKey, list);
          }
        }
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
    bool? sendInstructions,
  ) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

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
    } catch (e) {
      rethrow;
    }
    return Student.empty();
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
