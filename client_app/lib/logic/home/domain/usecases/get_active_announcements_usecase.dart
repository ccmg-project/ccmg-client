import '../entities/announcement.entity.dart';
import '../repositories/announcement_repository.dart';

class GetActiveAnnouncementsUseCase {
  final IAnnouncementRepository _repository;

  GetActiveAnnouncementsUseCase(this._repository);

  Future<List<AnnouncementEntity>> call() {
    return _repository.getActiveAnnouncements();
  }
}
