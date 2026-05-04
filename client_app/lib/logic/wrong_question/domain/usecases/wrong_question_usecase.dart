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
  Future<List<WrongQuestionEntity>> call() => repository.getAllWrongQuestionsToReview();
}
