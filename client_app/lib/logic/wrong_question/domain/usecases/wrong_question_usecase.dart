import '../entities/wrong_question_entity.dart';
import '../repositories/i_wrong_question_repository.dart';

class GetTotalWrongCountUseCase {
  final IWrongQuestionRepository repository;
  GetTotalWrongCountUseCase(this.repository);
  Future<int> call() => repository.getTotalWrongQuestionsCount();
}

class GetAllWrongQuestionsUseCase {
  final IWrongQuestionRepository repository;
  GetAllWrongQuestionsUseCase(this.repository);
  Future<List<WrongQuestionEntity>> call({int page = 1, int limit = 50}) => repository.getAllWrongQuestionsToReview(page: page, limit: limit);
}

class SubmitWrongQuestionRetryUseCase {
  final IWrongQuestionRepository repository;
  SubmitWrongQuestionRetryUseCase(this.repository);
  Future<bool> call(String id, String chosenOption) => repository.submitRetry(id, chosenOption);
}

class ClearAllWrongQuestionsUseCase {
  final IWrongQuestionRepository repository;
  ClearAllWrongQuestionsUseCase(this.repository);
  Future<void> call() => repository.clearAll();
}
