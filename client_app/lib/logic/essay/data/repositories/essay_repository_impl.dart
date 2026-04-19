import '../../domain/entities/essay_entity.dart';
import '../../domain/repositories/i_essay_repository.dart';
import '../datasources/essay_remote_data_source.dart';

class EssayRepositoryImpl implements IEssayRepository {
  final EssayRemoteDataSource remoteDataSource;

  EssayRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<EssayPrompt>> getEssays() async {
    return await remoteDataSource.getEssays();
  }
}
