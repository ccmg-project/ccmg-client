import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/network/dio_client.dart';
import '../data/datasources/dictionary_remote_data_source.dart';
import '../data/repositories/dictionary_repository_impl.dart';
import '../domain/entities/dictionary_entity.dart';
import '../domain/usecases/dictionary_usecase.dart';

final dictionaryRemoteDataSourceProvider = Provider<DictionaryRemoteDataSource>((ref) {
  return DictionaryRemoteDataSource(DioClient());
});

final dictionaryRepositoryProvider = Provider<DictionaryRepositoryImpl>((ref) {
  final dataSource = ref.watch(dictionaryRemoteDataSourceProvider);
  return DictionaryRepositoryImpl(dataSource);
});

final getDictionariesUseCaseProvider = Provider<GetDictionariesUseCase>((ref) {
  final repository = ref.watch(dictionaryRepositoryProvider);
  return GetDictionariesUseCase(repository);
});

final dictionaryListProvider = FutureProvider<List<DictionaryEntity>>((ref) async {
  final useCase = ref.watch(getDictionariesUseCaseProvider);
  return await useCase.execute();
});
