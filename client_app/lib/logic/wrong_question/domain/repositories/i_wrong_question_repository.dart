import '../entities/wrong_question_entity.dart';

abstract class IWrongQuestionRepository {
  Future<int> getTotalWrongQuestionsCount();
  Future<List<WrongQuestionEntity>> getAllWrongQuestionsToReview();
}
