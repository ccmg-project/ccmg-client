import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../data/datasources/announcement_remote_data_source.dart';
import '../data/repositories/announcement_repository_impl.dart';
import '../domain/repositories/announcement_repository.dart';
import '../domain/usecases/get_active_announcements_usecase.dart';
import '../domain/entities/announcement.entity.dart';

final announcementRemoteDataSourceProvider = Provider<AnnouncementRemoteDataSource>((ref) {
  final dioClient = DioClient();
  return AnnouncementRemoteDataSource(dioClient);
});

final announcementRepositoryProvider = Provider<IAnnouncementRepository>((ref) {
  final remoteDataSource = ref.watch(announcementRemoteDataSourceProvider);
  return AnnouncementRepositoryImpl(remoteDataSource);
});

final getActiveAnnouncementsUseCaseProvider = Provider<GetActiveAnnouncementsUseCase>((ref) {
  final repository = ref.watch(announcementRepositoryProvider);
  return GetActiveAnnouncementsUseCase(repository);
});

final activeAnnouncementsProvider = FutureProvider<List<AnnouncementEntity>>((ref) async {
  final usecase = ref.watch(getActiveAnnouncementsUseCaseProvider);
  return await usecase.call();
});
