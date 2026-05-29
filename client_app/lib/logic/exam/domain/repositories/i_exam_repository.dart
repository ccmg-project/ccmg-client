import '../entities/exam.entity.dart';
import '../entities/listquestion.entity.dart';
import '../entities/exam_history.entity.dart';

abstract class IExamRepository {
  Future<List<Exam>> getExamsByCategory(String category);
  Future<List<Exam>> getAllExams();
  Future<Exam> getExamDetails(String examId);
  Future<List<ListQuestion>> getQuestionsByCategory(String category);
  Future<List<ListQuestion>> getQuestionsByTopic(String topicNumber, {int limit = 20});
  Future<ListQuestion> getQuestionById(String questionId);
  Future<void> submitExam({
    required String examId,
    required int correctCount,
    required int totalQuestions,
    required int timeTakenSeconds,
    required Map<String, String?> userAnswers,
    required List<String> questionOrder,
  });
  Future<List<ExamHistory>> getMyHistory();
  Future<List<ExamHistory>> getHistoryByExam(String examId);
  Future<void> bookmarkQuestion(String questionId);
  Future<void> unbookmarkQuestion(String questionId);
  Future<List<ListQuestion>> getBookmarkedQuestions();
}
