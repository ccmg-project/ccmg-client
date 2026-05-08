import '../../domain/entities/wrong_question_entity.dart';
import '../../domain/repositories/i_wrong_question_repository.dart';
import '../datasources/wrong_question_remote_data_source.dart';

class WrongQuestionRepositoryImpl implements IWrongQuestionRepository {
  final WrongQuestionRemoteDataSource remoteDataSource;

  WrongQuestionRepositoryImpl(this.remoteDataSource);

  @override
  Future<int> getTotalWrongQuestionsCount() async {
    return await remoteDataSource.getMyStatistics();
  }

  @override
  Future<List<WrongQuestionEntity>> getAllWrongQuestionsToReview({int page = 1, int limit = 50}) async {
    return await remoteDataSource.getMyWrongQuestions(page: page, limit: limit);
  }

  @override
  Future<bool> submitRetry(String wrongQuestionId, String chosenOption) async {
    return await remoteDataSource.submitRetry(wrongQuestionId, chosenOption);
  }

  @override
  Future<void> clearAll() async {
    await remoteDataSource.clearAll();
  }
}
