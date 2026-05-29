import '../repositories/i_exam_repository.dart';
import '../entities/listquestion.entity.dart';

class GetQuestionsByTopicUseCase {
  final IExamRepository _repository;

  GetQuestionsByTopicUseCase(this._repository);

  Future<List<ListQuestion>> call(String topicNumber, {int limit = 20}) async {
    return await _repository.getQuestionsByTopic(topicNumber, limit: limit);
  }
}
