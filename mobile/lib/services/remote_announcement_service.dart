import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/announcement/announcement.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/abstract/offline_sync_service.dart';
import 'package:yaspo_mobile/model/offline_sync/offline_sync_request.dart';

class RemoteAnnouncementService extends AnnouncementService {
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
  final String _cacheKey = 'announcements';

  @override
  Future<List<Announcement>> getAnnouncements([
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    try {
      var response = await authenticatedDio.get(
        "/classes/$classId/announcements",
      );
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(cacheKey, data);
        return data.map((e) => Announcement.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Announcement.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    }
    return [];
  }

  @override
  Future<Announcement> addAnnouncement(
    String name,
    String content, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    
    if (!await _connectivity.hasInternet()) {
      String tempId = 'pending_${DateTime.now().millisecondsSinceEpoch}';
      var optimistic = Announcement(
        id: tempId,
        content: content,
        authorName: name,
        createdAt: DateTime.now().toIso8601String(),
        isPending: true,
      );

      var cachedData = await _cache.getCachedData(cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(optimistic.toJson());
      await _cache.cacheData(cacheKey, list);

      await GetIt.I<OfflineSyncService>().enqueueRequest(
        OfflineSyncRequest(
          tempId: tempId,
          method: 'PUT',
          url: "/classes/$classId/announcements",
          data: {"content": content},
          entityType: 'announcement',
          classId: classId,
        ),
      );

      return optimistic;
    }

    var response = await authenticatedDio.put(
      "/classes/$classId/announcements",
      data: {"content": content},
    );

    if (response.statusCode == 201) {
      var data = response.data;

      var newAnnouncement = Announcement(
        id: data['id'],
        content: content,
        authorName: name,
        createdAt: DateTime.now().toIso8601String(),
      );

      var cachedData = await _cache.getCachedData(cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(newAnnouncement.toJson());
      await _cache.cacheData(cacheKey, list);

      return newAnnouncement;
    } else {
      throw Exception('Failed to add announcement');
    }
  }

  @override
  Future deleteAnnouncement(
    String announcementId, [
    String classId = 'single',
  ]) async {
    String cacheKey = '${_cacheKey}_$classId';
    
    if (!await _connectivity.hasInternet()) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == announcementId);
        await _cache.cacheData(cacheKey, list);
      }

      if (!announcementId.startsWith('pending_')) {
        await GetIt.I<OfflineSyncService>().enqueueRequest(
          OfflineSyncRequest(
            tempId: announcementId,
            method: 'DELETE',
            url: "/classes/$classId/announcements/$announcementId",
            data: {},
            entityType: 'announcement',
            classId: classId,
          ),
        );
      }
      return;
    }

    var response = await authenticatedDio.delete(
      "/classes/$classId/announcements/$announcementId",
    );

    if (response.statusCode == 204) {
      var cachedData = await _cache.getCachedData(cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == announcementId);
        await _cache.cacheData(cacheKey, list);
      }
    } else {
      throw Exception('Failed to delete announcement');
    }
  }
}
