import 'package:get_it/get_it.dart';
import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/abstract/connectivity_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/announcement/announcement.dart';
import 'package:yaspo_mobile/abstract/local_cache_service.dart';
import 'package:yaspo_mobile/exceptions/network_exception.dart';

class RemoteAnnouncementService extends AnnouncementService {
  final ConnectivityBaseService _connectivity = GetIt.I<ConnectivityBaseService>();
  final LocalCacheBaseService _cache = GetIt.I<LocalCacheBaseService>();
  final String _cacheKey = 'announcements';

  @override
  Future<List<Announcement>> getAnnouncements() async {
    try {
      var response = await authenticatedDio.get("/announcements");
      if (response.statusCode == 200) {
        List<dynamic> data = response.data;
        await _cache.cacheData(_cacheKey, data);
        return data.map((e) => Announcement.fromJson(e)).toList();
      }
    } catch (_) {
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        return (cachedData as List)
            .map((e) => Announcement.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
  Future<List<Announcement>> getAnnouncements([
    String classId = 'single',
  ]) async {
    var response = await authenticatedDio.get(
      "/classes/$classId/announcements",
    );
    if (response.statusCode == 200) {
      List<dynamic> data = response.data;
      return data.map((e) => Announcement.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Announcement> addAnnouncement(String name, String content) async {
    if (!await _connectivity.hasInternet()) {
      throw OfflineException('No internet connection');
    }

  Future<Announcement> addAnnouncement(
    String name,
    String content, [
    String classId = 'single',
  ]) async {
    var response = await authenticatedDio.put(
      "/classes/$classId/announcements",
      data: {"content": content},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      var data = response.data;

      var newAnnouncement = Announcement(
        id: data['id'],
        content: content,
        authorName: name,
        createdAt: DateTime.now().toIso8601String(),
      );

      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      List<dynamic> list = cachedData != null ? List.from(cachedData) : [];
      list.add(newAnnouncement.toJson());
      await _cache.cacheData(_cacheKey, list);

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
    var response = await authenticatedDio.delete(
      "/classes/$classId/announcements/$announcementId",
    );

    if (response.statusCode == 204) {
      // Update Cache
      var cachedData = await _cache.getCachedData(_cacheKey);
      if (cachedData != null) {
        List<dynamic> list = List.from(cachedData);
        list.removeWhere((e) => e['id'] == announcementId);
        await _cache.cacheData(_cacheKey, list);
      }
    } else {
      throw Exception('Failed to delete announcement');
    }
  }
}
