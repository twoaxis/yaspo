import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/class_service.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/class/class_model.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteClassService extends ClassService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
  final String _cacheKey = 'classes';

  @override
  Future<List<ClassModel>> getClasses() async {
    try {
      var response = await authenticatedDio.get('/classes');
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(_cacheKey, data);
        return data.map((e) => ClassModel.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => ClassModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<void> createClass(String name) async {
    if (!await _connectivity.hasInternet()) {
      String tempId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
      var optimistic = ClassModel(id: tempId, name: name, isPending: true);

      var cachedData = await _cache.getCachedData(_cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(optimistic.toJson());
      await _cache.cacheData(_cacheKey, list);

      await GetIt.I<OfflineSyncService>().enqueueRequest(
        OfflineSyncRequest(
          tempId: tempId,
          method: 'POST',
          url: '/classes',
          data: {'name': name},
          entityType: 'class',
          classId: 'all',
        ),
      );
      return;
    }

    var response = await authenticatedDio.post(
      '/classes',
      data: {'name': name},
    );
    if (response.statusCode == 200) {
      var data = response.data;
      var newClass = ClassModel(id: data['id']?.toString() ?? '', name: name);
      
      var cachedData = await _cache.getCachedData(_cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(newClass.toJson());
      await _cache.cacheData(_cacheKey, list);
    } else {
      throw Exception('Failed to create class');
    }
  }

  @override
  Future<void> deleteClass(String id) async {
    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id']?.toString() == id);
        await _cache.cacheData(_cacheKey, list);
      }

      if (!id.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: id,
            method: 'DELETE',
            url: '/classes/$id',
            data: {},
            entityType: 'class',
            classId: 'all',
          ),
        );
      }
      return;
    }

    var response = await authenticatedDio.delete('/classes/$id');
    if (response.statusCode == 200) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id']?.toString() == id);
        await _cache.cacheData(_cacheKey, list);
      }
    } else {
      throw Exception('Failed to delete class');
    }
  }

  @override
  Future<void> updateClass(String id, String name) async {
    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id']?.toString() == id);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          item['name'] = name;
          item['isPending'] = true;
          list[index] = item;
          await _cache.cacheData(_cacheKey, list);
        }
      }

      if (!id.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: id,
            method: 'PUT',
            url: '/classes/$id',
            data: {'name': name},
            entityType: 'class',
            classId: 'all',
          ),
        );
      }
      return;
    }

    var response = await authenticatedDio.put(
      '/classes/$id',
      data: {'name': name},
    );
    if (response.statusCode == 200) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        int index = list.indexWhere((e) => e['id']?.toString() == id);
        if (index != -1) {
          var item = Map<String, dynamic>.from(list[index]);
          item['name'] = name;
          list[index] = item;
          await _cache.cacheData(_cacheKey, list);
        }
      }
    } else {
      throw Exception('Failed to update class');
    }
  }
}
