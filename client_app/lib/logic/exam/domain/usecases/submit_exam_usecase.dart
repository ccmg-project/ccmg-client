import '../repositories/i_exam_repository.dart';

class SubmitExamUseCase {
  final IExamRepository repository;

  SubmitExamUseCase(this.repository);

  Future<void> call({
    required String examId,
    required int correctCount,
    required int totalQuestions,
    required int timeTakenSeconds,
    required Map<String, String?> userAnswers,
    required List<String> questionOrder,
  }) async {
    return await repository.submitExam(
      examId: examId,
      correctCount: correctCount,
      totalQuestions: totalQuestions,
      timeTakenSeconds: timeTakenSeconds,
      userAnswers: userAnswers,
      questionOrder: questionOrder,
    );
  }
}
