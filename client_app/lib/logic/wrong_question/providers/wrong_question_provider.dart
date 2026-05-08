import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/datasources/wrong_question_remote_data_source.dart';
import '../data/repositories/wrong_question_repository_impl.dart';
import '../domain/entities/wrong_question_entity.dart';
import '../domain/usecases/wrong_question_usecase.dart';

// DI Providers
final wrongQuestionRepoProvider = Provider((ref) {
  return WrongQuestionRepositoryImpl(WrongQuestionRemoteDataSource());
});

final getTotalWrongCountProvider = FutureProvider.autoDispose<int>((ref) async {
  final useCase = GetTotalWrongCountUseCase(ref.watch(wrongQuestionRepoProvider));
  return await useCase.call();
});

final getAllWrongQuestionsProvider = FutureProvider.autoDispose<List<WrongQuestionEntity>>((ref) async {
  final useCase = GetAllWrongQuestionsUseCase(ref.watch(wrongQuestionRepoProvider));
  return await useCase.call(page: 1, limit: 50);
});

final submitWrongQuestionProvider = Provider((ref) {
  return SubmitWrongQuestionRetryUseCase(ref.watch(wrongQuestionRepoProvider));
});

final clearAllWrongQuestionsProvider = Provider((ref) {
  return ClearAllWrongQuestionsUseCase(ref.watch(wrongQuestionRepoProvider));
});
