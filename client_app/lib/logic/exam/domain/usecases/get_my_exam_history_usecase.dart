import '../entities/exam_history.entity.dart';
import '../repositories/i_exam_repository.dart';

class GetMyExamHistoryUseCase {
  final IExamRepository repository;

  GetMyExamHistoryUseCase(this.repository);

  Future<List<ExamHistory>> call() async {
    return await repository.getMyHistory();
  }
}
