import 'package:yaspo_mobile/model/announcement/announcement.dart';

abstract class AnnouncementService {
  Future<List<Announcement>> getAnnouncements();

  Future<Announcement> addAnnouncement(String name, String content);

  Future deleteAnnouncement(String announcementId);
}
