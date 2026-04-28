import '../entities/exam.entity.dart';
import '../repositories/i_exam_repository.dart';

class GetExamDetailsUseCase {
  final IExamRepository repository;

  GetExamDetailsUseCase(this.repository);

  Future<Exam> call(String examId) async {
    return await repository.getExamDetails(examId);
  }
}
