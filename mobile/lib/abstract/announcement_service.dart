import 'package:yaspo_mobile/model/announcement/announcement.dart';

abstract class AnnouncementService {
  Future<List<Announcement>> getAnnouncements([String classId = 'single']);

  Future<Announcement> addAnnouncement(
    String name,
    String content, [
    String classId = 'single',
  ]);

  Future deleteAnnouncement(String announcementId, [String classId = 'single']);
}
