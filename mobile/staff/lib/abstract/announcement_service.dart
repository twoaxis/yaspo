import 'package:yaspo_staff/model/announcement/announcement.dart';

abstract class AnnouncementService {
  Future<List<Announcement>> getAnnouncements();

  Future<Announcement> addAnnouncement({
    required String content,
    required String authorName,
  });

  Future deleteAnnouncement({required String announcementId});
}
