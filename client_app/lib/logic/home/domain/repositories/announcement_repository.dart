import '../entities/announcement.entity.dart';

abstract class IAnnouncementRepository {
  Future<List<AnnouncementEntity>> getActiveAnnouncements();
}
