import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:yaspo_mobile/abstract/staff_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/enums/permission.dart';
import 'package:yaspo_mobile/exceptions/staff_exception.dart';
import 'package:yaspo_mobile/exceptions/student_exception.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/model/staff/staff.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteStaffService extends StaffService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
  final String _cacheKey = 'staff';

  @override
  Future<List<Staff>> getStaff() async {
    try {
      var response = await authenticatedDio.get("/staff");
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(_cacheKey, data);
        return data.map((e) => Staff.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Staff.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<Staff> addStaff(
    String name,
    String email,
    bool autoGenerate,
    String? password,
    bool? sendInstructions, {
    List<Permission>? permissions,
  }) async {
    Map<String, dynamic> data = {
      'name': name,
      'email': email,
      'autogenerate_password': autoGenerate,
    };

    if (permissions != null) {
      data['permissions'] = permissions.map((e) => e.name).toList();
    }

    if (!autoGenerate) {
      data['password'] = password;
      data['send_instructions'] = sendInstructions;
    }

    if (!await _connectivity.hasInternet()) {
      String tempId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
      var optimistic = Staff(
        id: tempId,
        name: name,
        email: email,
        permissions: permissions ?? [],
        createdAt: DateTime.now().toString(),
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
          url: '/staff',
          data: data,
          entityType: 'staff',
          classId: 'all',
        ),
      );

      return optimistic;
    }

    try {
      var response = await authenticatedDio.put('/staff', data: data);
      if (response.statusCode == 200) {
        var newStaff = Staff(
          id: response.data['id'],
          name: name,
          email: email,
          permissions: permissions ?? [],
          createdAt: DateTime.now().toString(),
        );

        var cachedData = await _cache.getCachedData(_cacheKey);
        List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
        list.add(newStaff.toJson());
        await _cache.cacheData(_cacheKey, list);

        return newStaff;
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 409) {
        throw EmailAlreadyExist();
      }
    } catch (e) {
      rethrow;
    }
    return Staff.empty();
  }

  @override
  Future<void> deleteStaff(String id) async {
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
            url: '/staff/$id',
            data: {},
            entityType: 'staff',
            classId: 'all',
          ),
        );
      }
      return;
    }

    var response = await authenticatedDio.delete('/staff/$id');

    if (response.statusCode == 200) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == id);
        await _cache.cacheData(_cacheKey, list);
      }
    } else {
      throw Exception('Failed to delete staff');
    }
  }

  @override
  Future<void> updateStaff(
    String id, {
    String? name,
    String? email,
    List<Permission>? permissions,
  }) async {
    Map<String, dynamic> data = {};
    if (name != null) data['name'] = name;
    if (email != null) data['email'] = email;
    if (permissions != null) {
      data['permissions'] = permissions.map((e) => e.name).toList();
    }

    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id'] == id);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          if (name != null) item['name'] = name;
          if (email != null) item['email'] = email;
          if (permissions != null) {
            item['permissions'] = permissions.map((e) => e.name).toList();
          }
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
            url: '/staff/$id',
            data: data,
            entityType: 'staff',
            classId: 'all',
          ),
        );
      }
      return;
    }

    try {
      var response = await authenticatedDio.patch('/staff/$id', data: data);

      if (response.statusCode == 200) {
        var cachedData = await _cache.getCachedData(_cacheKey);
        if (cachedData != null) {
          List<dynamic> list = List.from(cachedData);
          int index = list.indexWhere((e) => e['id'] == id);
          if (index != -1) {
            var item = Map<String, dynamic>.from(list[index]);
            if (name != null) item['name'] = name;
            if (email != null) item['email'] = email;
            if (permissions != null) {
              item['permissions'] = permissions.map((e) => e.name).toList();
            }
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
  Future<void> resetStaffPassword(
    String id,
    bool autoGenerate,
    String? password,
    bool? sendInstructions,
  ) async {
    Map<String, dynamic> data = {'autogenerate_password': autoGenerate};
    if (!autoGenerate) {
      data['password'] = password;
      data['send_instructions'] = sendInstructions;
    }
    var response = await authenticatedDio.post(
      '/staff/$id/password',
      data: data,
    );
    if (response.statusCode != 200) {
      throw Exception('Failed to reset password');
    }
  }

  @override
  Future<Staff> getStaffById(String id) async {
    try {
      var response = await authenticatedDio.get("/staff/$id");
      if (response.statusCode == 200) {
        await _cache.cacheData('${_cacheKey}_$id', response.data);
        return Staff.fromJson(response.data);
      }
    } on DioException catch (e) {
      var cachedData = await _cache.getCachedData('${_cacheKey}_$id');
      if (cachedData != null) {
        return Staff.fromJson(cachedData);
      }

      if (e.response?.statusCode == 404) {
        throw UserNotFoundException();
      }
    } catch (e) {
      rethrow;
    }
    return Staff.empty();
  }

  @override
  Future<List<ClassModel>> getStaffClasses(String staffId) async {
    String cacheKey = 'staff_${staffId}_classes';
    try {
      var response = await authenticatedDio.get('/staff/$staffId/classes');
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
  Future<void> assignClasses(String id, List<String> classIds) async {
    try {
      var response = await authenticatedDio.post(
        '/staff/$id/classes',
        data: {'classIds': classIds},
      );
      if (response.statusCode == 200) {
        // Clear classes cache
        await _cache.clearCache('staff_${id}_classes');
        return;
      }
    } catch (e) {
      rethrow;
    }
    throw Exception('Failed to assign classes to staff');
  }
}
