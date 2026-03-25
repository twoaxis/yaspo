import 'package:yaspo_mobile/abstract/announcement_service.dart';
import 'package:yaspo_mobile/core/authenticated_dio.dart';
import 'package:yaspo_mobile/model/announcement/announcement.dart';

class RemoteAnnouncementService extends AnnouncementService {
  @override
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

      return Announcement(
        id: data['id'],
        content: content,
        authorName: name,
        createdAt: DateTime.now().toIso8601String(),
      );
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

    if (response.statusCode != 204) {
      throw Exception('Failed to delete announcement');
    }
  }
}
