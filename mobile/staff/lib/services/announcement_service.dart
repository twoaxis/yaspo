import 'dart:developer';
import 'package:yaspo_educators/core/api_network.dart';
import 'package:yaspo_educators/model/announcement/announcement.dart';

class AnnouncementServices {
  final ApiClient apiClient = ApiClient();

  Future<List<Announcements>?> getAnnouncements() async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "GET",
      url: "/announcements",
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = response.data;
      log(data.toString());
      return data.map((e) => Announcements.fromJson(e)).toList();
    }
    return [];
  }

  Future<Announcements> addAnnouncement({
    required String content,
    required String authorName,
  }) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "PUT",
      url: "/announcements",
      data: {"content": content},
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final data = response.data;

      return Announcements(
        id: data['id'],
        content: content,
        authorName: authorName,
        createdAt: DateTime.now().toIso8601String(),
      );
    } else {
      throw Exception('Failed to add announcement');
    }
  }

  Future<void> deleteAnnouncement({required String announcementId}) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "DELETE",
      url: "/announcements/$announcementId",
    );
    if (response.statusCode != 200 &&
        response.statusCode != 204 &&
        response.statusCode != 202) {
      throw Exception('Failed to delete announcement');
    }
  }
}
