import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/student_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/student/student.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteStudentService extends StudentService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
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
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogenerate_password': autoGenerate,
    };
    if (!autoGenerate) {
      data['password'] = password;
      data["send_instructions"] = sendInstructions;
    }

    if (!await _connectivity.hasInternet()) {
      String tempId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
      var optimistic = Student(
        id: tempId,
        name: name,
        email: email,
        createdAt: DateTime.now().toIso8601String(),
        isPending: true,
      );

      var cachedData = await _cache.getCachedData(_cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(optimistic.toJson());
      await _cache.cacheData(_cacheKey, list);

      await GetIt.I<OfflineSyncService>().enqueueRequest(
        OfflineSyncRequest(
          tempId: tempId,
          method: 'PUT',
          url: '/students',
          data: data,
          entityType: 'student',
          classId: 'all',
        ),
      );

      return optimistic;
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
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == id);
        await _cache.cacheData(_cacheKey, list);
      }

      if (!id.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: id,
            method: 'DELETE',
            url: '/students/$id',
            data: {},
            entityType: 'student',
            classId: 'all',
          ),
        );
      }
      return;
    }

    var response = await authenticatedDio.delete('/students/$id');

    if (response.statusCode == 200) {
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
    Map<String, dynamic> data = {'name': name, 'email': email};

    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id'] == id);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          item['name'] = name;
          item['email'] = email;
          item['isPending'] = true;
          list[index] = item;
          await _cache.cacheData(_cacheKey, list);
        }
      }

      if (!id.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: id,
            method: 'PATCH',
            url: '/students/$id',
            data: data,
            entityType: 'student',
            classId: 'all',
          ),
        );
      }
      return;
    }

    try {
      var response = await authenticatedDio.patch('/students/$id', data: data);
      if (response.statusCode == 200) {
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
    String cacheKey = '${_cacheKey}_$id';
    try {
      var response = await authenticatedDio.get('/students/$id');
      if (response.statusCode == 200) {
        await _cache.cacheData(cacheKey, response.data);
        return Student.fromJson(response.data);
      }
    } on DioException catch (e) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return Student.fromJson(Map<String, dynamic>.from(cachedData));
      }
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
    String cacheKey = 'student_${studentId}_classes';
    try {
      var response = await authenticatedDio.get('/students/$studentId/classes');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(cacheKey, data);
        return data.map((e) => ClassModel.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => ClassModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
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
        // Clear classes cache
        await _cache.clearCache('student_${studentId}_classes');
        return;
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to assign classes to student');
  }
}
