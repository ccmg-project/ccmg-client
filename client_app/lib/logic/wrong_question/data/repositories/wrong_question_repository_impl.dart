import '../../domain/entities/wrong_question_entity.dart';
import '../../domain/repositories/i_wrong_question_repository.dart';
import '../datasources/wrong_question_remote_data_source.dart';

class WrongQuestionRepositoryImpl implements IWrongQuestionRepository {
  final WrongQuestionRemoteDataSource remoteDataSource;

  WrongQuestionRepositoryImpl(this.remoteDataSource);

  @override
  Future<int> getTotalWrongQuestionsCount() async {
    final histories = await remoteDataSource.getMyHistories();
    int totalWrong = 0;
    for (var h in histories) {
      totalWrong += h.wrongCount;
    }
    return totalWrong;
  }

  @override
  Future<List<WrongQuestionEntity>> getAllWrongQuestionsToReview() async {
    final histories = await remoteDataSource.getMyHistories();
    List<WrongQuestionEntity> allWrongQuestions = [];

    // Gọi detail để gom tất cả câu sai của mọi bài thi
    for (var h in histories) {
      if (h.wrongCount > 0) {
        final wrongs = await remoteDataSource.getWrongQuestionsFromHistory(h.id);
        allWrongQuestions.addAll(wrongs);
      }
    }
    return allWrongQuestions;
  }
}
