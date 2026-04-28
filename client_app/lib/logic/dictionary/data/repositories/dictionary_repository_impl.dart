import '../../domain/entities/dictionary_entity.dart';
import '../../domain/repositories/dictionary_repository.dart';
import '../datasources/dictionary_remote_data_source.dart';

class DictionaryRepositoryImpl implements IDictionaryRepository {
  final DictionaryRemoteDataSource remoteDataSource;

  DictionaryRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<DictionaryEntity>> getDictionaries() async {
    return await remoteDataSource.getDictionaries();
  }
}
