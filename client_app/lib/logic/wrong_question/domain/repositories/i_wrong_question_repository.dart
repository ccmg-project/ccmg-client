import '../entities/wrong_question_entity.dart';

abstract class IWrongQuestionRepository {
  Future<int> getTotalWrongQuestionsCount();
  Future<List<WrongQuestionEntity>> getAllWrongQuestionsToReview({int page = 1, int limit = 50});
  Future<bool> submitRetry(String wrongQuestionId, String chosenOption);
  Future<void> clearAll();
}
