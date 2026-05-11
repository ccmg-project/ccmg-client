import '../../domain/entities/announcement.entity.dart';
import '../../domain/repositories/announcement_repository.dart';
import '../datasources/announcement_remote_data_source.dart';

class AnnouncementRepositoryImpl implements IAnnouncementRepository {
  final AnnouncementRemoteDataSource _remoteDataSource;

  AnnouncementRepositoryImpl(this._remoteDataSource);

  @override
  Future<List<AnnouncementEntity>> getActiveAnnouncements() async {
    // The implementation calls the remote data source and returns Entities
    // (Models inherit from Entities, so they are valid return types)
    return await _remoteDataSource.getActiveAnnouncements();
  }
}
