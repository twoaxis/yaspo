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

  Future<void> addAnnouncement({required String content}) async {
    final response = await apiClient.sendAuthorizedRequest(
      method: "PUT",
      url: "/announcements",
      data: {"content": content},
    );
  }
}
