import 'dart:developer';
import 'package:yaspo_staff/abstract/announcement_service.dart';
import 'package:yaspo_staff/core/authenticated_dio.dart';
import 'package:yaspo_staff/model/announcement/announcement.dart';

class RemoteAnnouncementService extends AnnouncementService {
  @override
  Future<List<Announcement>> getAnnouncements() async {
    final response = await authenticatedDio.get("/announcements");
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      log(data.toString());
      return data.map((e) => Announcement.fromJson(e)).toList();
    }
    return [];
  }

  @override
  Future<Announcement> addAnnouncement({
    required String content,
    required String authorName,
  }) async {
    final response = await authenticatedDio.put("/announcements", data: {
      "content": content,
    });

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;

      return Announcement(
        id: data['id'],
        content: content,
        authorName: authorName,
        createdAt: DateTime.now().toIso8601String(),
      );
    } else {
      throw Exception('Failed to add announcement');
    }
  }

  @override
  Future<void> deleteAnnouncement({required String announcementId}) async {
    final response = await authenticatedDio.delete("/announcements/$announcementId");

    if (response.statusCode != 204) {
      throw Exception('Failed to delete announcement');
    }
  }
}
